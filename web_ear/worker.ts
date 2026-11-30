/// <reference lib="webworker" />
// The ear of the web build (lib/recite/ear_web.dart), in a background thread so the page never stutters: sherpa-onnx's
// WebAssembly runtime (web/ear/sherpa-onnx) with the streaming model (kept in the browser after the first download,
// checked by its SHA-256), and @talqin/tracker (the TypeScript copy of the tracker, the same as the phone's Dart one).
// From talqin-web's src/device/worker.ts, with a session number on each recitation's messages.
//
// Page -> worker: init {base, model: [urls], tokens: [urls], headers ({url: {name: value}}: the key Talqin's files ask),
//   sha, sounds (JSON text), version, sura, ayah, check},
//   start {session, word, opts, within (a lesson's first and last word), near (the pages in view, first and last
//   word)}, audio {pcm} (16 kHz, about 0.1 s each), seek {word}, stop.
// Worker -> page: progress {loaded, total}, starting, ready {speed}, error {message},
//   out {session, json (the messages), t (seconds of audio heard so far)}, done {session}.
//
// Built by tool/build_web_ear.sh into web/ear/worker.js.
import { Hearing, Locator, recognizer, Sounds, Tracker, type Runtime, type TrackOptions } from '@talqin/tracker'

declare const self: DedicatedWorkerGlobalScope
const SR = 16000
const CACHE = 'talqin-stream'

let hearing: Hearing | null = null
let tracker: Tracker | null = null
let session = 0
let waiting: MessageEvent[] = [] // messages that came before the model was ready

const post = (msg: object) => self.postMessage(msg)

async function sha256(data: Uint8Array): Promise<string> {
  const d = new Uint8Array(await crypto.subtle.digest('SHA-256', data))
  return Array.from(d, (b) => b.toString(16).padStart(2, '0')).join('')
}

/** A file from the first address that gives it (whole, and right when its SHA-256 is known); from the browser's cache
 * when it has it (the address carries the model's version). */
async function cached(urls: string[], version: string, headers: Record<string, Record<string, string>>, sha?: string,
  progress?: (loaded: number, total: number) => void): Promise<Uint8Array> {
  let cache: Cache | null = null
  try {
    cache = await caches.open(CACHE)
  } catch {
    // no Cache Storage (an old browser, a private window): the browser's ordinary cache still helps
  }
  for (const url of urls) {
    const hit = cache ? await cache.match(url) : undefined
    if (hit) return new Uint8Array(await hit.arrayBuffer())
  }
  let last: unknown = null
  for (const url of urls) {
    try {
      const res = await fetch(url, { headers: headers[url] ?? {} })
      if (!res.ok || !res.body) throw new Error(`${url}: ${res.status}`)
      const total = Number(res.headers.get('Content-Length')) || 0
      const reader = res.body.getReader()
      const parts: Uint8Array[] = []
      let loaded = 0
      for (;;) {
        const { done, value } = await reader.read()
        if (done) break
        parts.push(value)
        loaded += value.length
        progress?.(loaded, total)
      }
      const data = new Uint8Array(loaded)
      let at = 0
      for (const p of parts) {
        data.set(p, at)
        at += p.length
      }
      if (sha && (await sha256(data)) !== sha) throw new Error(`${url}: not the expected file`)
      if (cache) {
        try {
          await cache.put(url, new Response(data))
          for (const old of await cache.keys()) if (!old.url.includes(version)) await cache.delete(old) // older models
        } catch {
          // full, or private: it will be downloaded again next time
        }
      }
      return data
    } catch (e) {
      last = e
    }
  }
  throw last ?? new Error('no address for a model file')
}

function loadRuntime(base: string): Promise<Runtime> {
  return new Promise((resolve, reject) => {
    const g = self as unknown as Record<string, unknown>
    g.Module = {
      locateFile: (path: string) => base + path,
      print: () => undefined,
      printErr: () => undefined,
      onAbort: (why: unknown) => reject(new Error(`runtime: ${why}`)),
      onRuntimeInitialized: () =>
        resolve({ Module: g.Module, createOnlineRecognizer: g.createOnlineRecognizer as Runtime['createOnlineRecognizer'] }),
    }
    importScripts(base + 'sherpa-onnx-asr.js', base + 'sherpa-onnx-wasm-main-asr.js')
  })
}

/** How many times faster than real time this device hears: 1 s to warm up, then 4 s of quiet noise. */
function speedTest(h: Hearing): number {
  let seed = 1
  const noise = Float32Array.from({ length: 5 * SR }, () => {
    seed = (seed * 16807) % 2147483647
    return (seed / 2147483647 - 0.5) * 0.02
  })
  h.begin()
  for (let k = 0; k < SR; k += SR / 10) h.feed(noise.subarray(k, k + SR / 10))
  const t = performance.now()
  for (let k = SR; k < noise.length; k += SR / 10) h.feed(noise.subarray(k, k + SR / 10))
  const took = (performance.now() - t) / 1000
  h.begin()
  return 4 / Math.max(took, 1e-3)
}

interface Init {
  base: string
  model: string[]
  tokens: string[]
  headers?: Record<string, Record<string, string>>
  sha?: string
  sounds: string
  version: string
  sura: Uint8Array
  ayah: Uint16Array
  check: boolean
}

async function init(msg: Init) {
  try {
    const [model, tokens] = await Promise.all([
      cached(msg.model, msg.version, msg.headers ?? {}, msg.sha, (loaded, total) => post({ type: 'progress', loaded, total })),
      cached(msg.tokens, msg.version, msg.headers ?? {}),
    ])
    post({ type: 'starting' })
    const rt = await loadRuntime(msg.base)
    const M = rt.Module as { FS_createDataFile: (...a: unknown[]) => void }
    M.FS_createDataFile('/', 'model.onnx', model, true, true, true)
    M.FS_createDataFile('/', 'tokens.txt', tokens, true, true, true)
    const sounds = new Sounds(JSON.parse(msg.sounds))
    hearing = new Hearing(recognizer(rt, '/model.onnx', '/tokens.txt'), sounds)
    tracker = new Tracker(sounds, new Locator(sounds), msg.sura, msg.ayah)
    post({ type: 'ready', speed: msg.check ? speedTest(hearing) : 0 })
    const early = waiting
    waiting = []
    for (const e of early) handle(e)
  } catch (ex) {
    post({ type: 'error', message: ex instanceof Error ? ex.message : String(ex) })
  }
}

function handle(e: MessageEvent) {
  const msg = e.data
  if (msg.type === 'init') {
    void init(msg as Init)
    return
  }
  if (!hearing || !tracker) {
    waiting.push(e)
    return
  }
  try {
    if (msg.type === 'start') {
      session = msg.session
      hearing.begin()
      tracker.start(msg.word ?? null, msg.opts as TrackOptions, (msg.within as [number, number] | undefined) ?? null,
        (msg.near as [number, number] | undefined) ?? null)
    } else if (msg.type === 'audio') {
      const pcm = msg.pcm as Float32Array
      const outs = tracker.update(pcm, hearing.feed(pcm), hearing.fedS)
      if (tracker.canRestart() && hearing.segmentTokens) hearing.restart()
      post({ type: 'out', session, json: JSON.stringify(outs), t: hearing.fedS })
    } else if (msg.type === 'seek') {
      tracker.seek(msg.word) // what was said before it is not heard again from there
    } else if (msg.type === 'stop') {
      const outs = tracker.update(new Float32Array(0), hearing.flush(), hearing.fedS + 0.5)
      post({ type: 'out', session, json: JSON.stringify([...outs, ...tracker.stop()]), t: hearing.fedS })
      post({ type: 'done', session })
    }
  } catch (ex) {
    post({ type: 'error', message: ex instanceof Error ? ex.message : String(ex) })
  }
}

self.onmessage = handle
