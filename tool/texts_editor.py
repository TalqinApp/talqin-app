"""A page to edit the app's texts (lib/l10n/app_ar.arb and app_en.arb) beside the screens they are on, served on this
computer only. A text saved with Enter goes into its .arb file at once (green: done); a text changed in the file
itself, or new there, shows orange; the page follows the files as they change (every 2 s).

  python3 tool/texts_map.py <folder>       (after the screen test: the screens and the texts on them, map.json)
  python3 tool/texts_editor.py <folder>    ->  http://127.0.0.1:8765

<folder>/status.json keeps what was saved here, and the texts as they were the first time (to tell what changed in the
files since); <folder>/edits.jsonl every save, with the text before it. A save that drops a {placeholder} or leaves a
brace open is refused (the app would not build).
"""
import json
import os
import re
import sys
import threading
import time
import webbrowser
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, unquote, urlparse

ROOT = Path(__file__).resolve().parents[1]
L10N = Path(os.environ.get("TALQIN_L10N", ROOT / "lib/l10n"))  # another folder: tests on copies
FILES = {"ar": L10N / "app_ar.arb", "en": L10N / "app_en.arb"}  # ar: the template
folder = Path(sys.argv[1]).resolve()
PORT = next((int(a) for a in sys.argv[2:] if a.isdigit()), 8765)
STATUS, EDITS, MAP = folder / "status.json", folder / "edits.jsonl", folder / "map.json"
LINE = re.compile(r'^(\s*)("(?:[^"\\]|\\.)*")\s*:\s*("(?:[^"\\]|\\.)*")(,?)\s*$')
lock = threading.Lock()


def read(lang):
    """key -> (line, text) of an .arb file: its texts (top level), not their @ notes."""
    content = FILES[lang].read_text(encoding="utf-8")
    data = json.loads(content)
    out = {}
    for i, line in enumerate(content.split("\n"), 1):
        m = LINE.match(line)
        if not m:
            continue
        key, text = json.loads(m.group(2)), json.loads(m.group(3))
        if key not in out and not key.startswith("@") and data.get(key) == text:
            out[key] = (i, text)
    return out


def placeholders(key):
    """The placeholders a text must keep: the template's (its @key note)."""
    data = json.loads(FILES["ar"].read_text(encoding="utf-8"))
    return list(((data.get("@" + key) or {}).get("placeholders") or {}).keys())


def problem(key, old, new):
    """Why a new text cannot be saved (None: it can)."""
    if not new.strip():
        return "Empty: write the text (Esc puts the file's back)."
    depth = 0
    for ch in new:
        depth += {"{": 1, "}": -1}.get(ch, 0)
        if depth < 0:
            break
    if depth != 0:
        return "A brace { } is left open or closed twice."
    for name in placeholders(key):
        if re.search(r"\{" + name + r"[,}]", old) and not re.search(r"\{" + name + r"[,}]", new):
            return f"Keep {{{name}}} in the text: the app puts a value there."
    return None


def status():
    if STATUS.exists():
        return json.loads(STATUS.read_text(encoding="utf-8"))
    st = {"base": {lang: {k: t for k, (_, t) in read(lang).items()} for lang in FILES}, "saved": {lang: {} for lang in FILES}}
    STATUS.write_text(json.dumps(st, ensure_ascii=False), encoding="utf-8")
    return st


def version():
    return ":".join(str(p.stat().st_mtime_ns) if p.exists() else "0" for p in (*FILES.values(), STATUS, MAP))


_uses = {"version": None, "found": {}}


def uses(keys):
    """key -> where the code uses it (file:line, a few), read again when the texts change."""
    v = version()
    if _uses["version"] != v:
        found = {}
        rx = re.compile(r"(?:\bt|AppLocalizations\.of\([^)]*\))\.(\w+)")
        for f in sorted((ROOT / "lib").rglob("*.dart")):
            if "l10n" in f.parts:
                continue
            for i, line in enumerate(f.read_text(encoding="utf-8").split("\n"), 1):
                for m in rx.finditer(line):
                    if m.group(1) in keys and len(found.setdefault(m.group(1), [])) < 5:
                        found[m.group(1)].append(f"{f.relative_to(ROOT)}:{i}")
        _uses.update(version=v, found=found)
    return _uses["found"]


def state():
    st = status()
    files = {lang: read(lang) for lang in FILES}
    texts = {}
    for lang, d in files.items():
        for key, (line, text) in d.items():
            base, saved = st["base"][lang].get(key), st["saved"][lang].get(key)
            if saved is not None:
                s = "done" if saved == text else "changed"
            elif base is None:
                s = "new"
            else:
                s = "changed" if base != text else "todo"
            texts.setdefault(key, {})[lang] = {"line": line, "text": text, "status": s}
    order = sorted(texts, key=lambda k: (files["ar"].get(k, (10**9,))[0], files["en"].get(k, (10**9,))[0]))
    shots = json.loads(MAP.read_text(encoding="utf-8"))["shots"] if MAP.exists() else []
    return {"version": version(), "order": order, "texts": texts, "shots": shots, "uses": uses(set(texts))}


def save(key, lang, new):
    with lock:
        path = FILES[lang]
        content = path.read_text(encoding="utf-8")
        data = json.loads(content)
        old = data.get(key)
        if not isinstance(old, str):
            return {"error": f"{key} is not in {path.name} any more."}
        why = problem(key, old, new)
        if why:
            return {"error": why}
        lines = content.split("\n")
        for i, line in enumerate(lines):
            m = LINE.match(line)
            if m and json.loads(m.group(2)) == key and json.loads(m.group(3)) == old:
                lines[i] = f"{m.group(1)}{m.group(2)}: {json.dumps(new, ensure_ascii=False)}{m.group(4)}"
                break
        else:
            return {"error": f"{key}: its line in {path.name} is not as expected (edit it there)."}
        out = "\n".join(lines)
        if json.loads(out).get(key) != new:
            return {"error": "Not saved: the file would not read back the same."}
        tmp = path.with_name(path.name + ".tmp")
        tmp.write_text(out, encoding="utf-8")
        os.replace(tmp, path)
        st = status()
        st["saved"][lang][key] = new
        STATUS.write_text(json.dumps(st, ensure_ascii=False), encoding="utf-8")
        with EDITS.open("a", encoding="utf-8") as f:
            f.write(json.dumps({"at": time.strftime("%Y-%m-%d %H:%M:%S"), "key": key, "lang": lang, "before": old,
                                "after": new}, ensure_ascii=False) + "\n")
        return {"ok": True, "version": version()}


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def send(self, code, body, kind="application/json; charset=utf-8"):
        data = body if isinstance(body, bytes) else body.encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", kind)
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        url = urlparse(self.path)
        if url.path == "/":
            return self.send(200, PAGE, "text/html; charset=utf-8")
        if url.path == "/api/state":
            since = parse_qs(url.query).get("v", [""])[0]
            if since and since == version():
                return self.send(200, '{"same": true}')
            return self.send(200, json.dumps(state(), ensure_ascii=False))
        if url.path.startswith("/shots/"):
            name = unquote(url.path[len("/shots/"):])
            f = (folder / "shots" / name).resolve()
            if f.parent == (folder / "shots").resolve() and f.suffix == ".png" and f.exists():
                return self.send(200, f.read_bytes(), "image/png")
        self.send(404, '{"error": "not here"}')

    def do_POST(self):
        if urlparse(self.path).path != "/api/save":
            return self.send(404, '{"error": "not here"}')
        # only this page (a page of another site cannot write the files)
        if self.headers.get("Origin") not in (None, f"http://127.0.0.1:{PORT}", f"http://localhost:{PORT}"):
            return self.send(403, '{"error": "not from this page"}')
        body = json.loads(self.rfile.read(int(self.headers.get("Content-Length", "0"))) or b"{}")
        key, lang, text = body.get("key"), body.get("lang"), body.get("text")
        if lang not in FILES or not isinstance(key, str) or not isinstance(text, str):
            return self.send(400, '{"error": "a key, a language and a text"}')
        self.send(200, json.dumps(save(key, lang, text), ensure_ascii=False))


PAGE = r"""<!doctype html><html lang=en><meta charset=utf-8><meta name=viewport content="width=device-width,initial-scale=1">
<title>Talqin texts</title>
<style>
:root{--bg:#f3f6f4;--card:#fff;--line:#dde5e1;--text:#1d2a24;--soft:#5f6f68;--green:#1f9d5c;--greenbg:#e6f6ec;
--orange:#e8890c;--orangebg:#fff2df;--blue:#2b6cd4;--red:#c62828}
*{box-sizing:border-box}body{margin:0;font:14px/1.5 system-ui,sans-serif;background:var(--bg);color:var(--text)}
header{position:sticky;top:0;z-index:5;display:flex;flex-wrap:wrap;gap:10px;align-items:center;padding:10px 16px;
background:#0b6b4f;color:#fff}header h1{font-size:16px;margin:0 8px 0 0}
header input,header select,header button{font:inherit;padding:5px 9px;border-radius:8px;border:1px solid #ffffff55}
header input{width:220px}.tabs button{background:#ffffff22;color:#fff;cursor:pointer}.tabs button.on{background:#fff;color:#0b6b4f}
.progress{font-size:12.5px;opacity:.95}.legend span{display:inline-block;padding:0 7px;border-radius:6px;margin-inline-start:4px;font-size:12px}
.wrap{display:flex;min-height:calc(100vh - 52px)}
aside{width:270px;flex:none;border-inline-end:1px solid var(--line);background:var(--card);overflow:auto;height:calc(100vh - 52px);position:sticky;top:52px}
aside a{display:flex;justify-content:space-between;gap:6px;padding:6px 12px;color:var(--text);text-decoration:none;font-size:12.5px;border-bottom:1px solid #f0f3f1}
aside a.on{background:#e3efe9;font-weight:700}aside a.all{color:var(--green)}aside small{color:var(--soft)}
main{flex:1;padding:16px;min-width:0}
.screen{display:flex;gap:18px;align-items:flex-start}.pic{flex:none;position:sticky;top:68px}
.pic img{width:330px;border-radius:12px;border:1px solid var(--line);display:block;cursor:zoom-in}
.variants{display:flex;flex-wrap:wrap;gap:4px;margin-bottom:6px}.variants button{font:inherit;font-size:12px;padding:2px 8px;border-radius:7px;border:1px solid var(--line);background:#fff;cursor:pointer}
.variants button.on{background:#0b6b4f;color:#fff}
.nav{display:flex;gap:6px;margin-top:8px}.nav button{flex:1;font:inherit;padding:5px;border-radius:8px;border:1px solid var(--line);background:#fff;cursor:pointer}
.rows{flex:1;min-width:0}h2{margin:0 0 10px;font-size:17px}
.row{background:var(--card);border:1px solid var(--line);border-radius:12px;padding:10px 12px;margin-bottom:10px}
.meta{display:flex;flex-wrap:wrap;gap:10px;align-items:baseline;font-size:12px;color:var(--soft);margin-bottom:6px}
.meta code{font-size:12.5px;color:var(--text)}.meta a{color:var(--blue);cursor:pointer}
.fields{display:grid;grid-template-columns:1fr 1fr;gap:8px}
textarea{width:100%;font:15px/1.6 system-ui,sans-serif;padding:7px 9px;border-radius:9px;border:2px solid var(--line);resize:vertical;min-height:40px;background:#fff;color:var(--text)}
textarea[dir=rtl]{font-size:16px}
textarea.done{border-color:var(--green);background:var(--greenbg)}
textarea.changed,textarea.new{border-color:var(--orange);background:var(--orangebg)}
textarea.dirty{border-color:var(--blue);border-style:dashed;background:#fff}
.err{color:var(--red);font-size:12.5px;margin-top:4px}.lbl{font-size:11.5px;color:var(--soft);display:flex;justify-content:space-between}
.empty{color:var(--soft);padding:30px;text-align:center}
@media(max-width:900px){.wrap{display:block}aside{width:auto;height:auto;position:static;max-height:30vh}.screen{display:block}.pic{position:static}.fields{grid-template-columns:1fr}}
</style>
<header>
  <h1>Talqin texts</h1>
  <span class=tabs><button id=vScreens>Screens</button> <button id=vAll>All texts</button></span>
  <input id=q placeholder="Search a key or a text">
  <select id=f><option value=all>All</option><option value=todo>To do</option><option value=done>Done</option>
    <option value=changed>Changed in the file</option><option value=new>New in the file</option></select>
  <span class=progress id=prog></span>
  <span class=legend><span style="background:var(--greenbg);color:var(--green)">done</span><span style="background:var(--orangebg);color:var(--orange)">changed in file</span><span style="border:1px dashed var(--blue);color:var(--blue)">not saved</span></span>
</header>
<div class=wrap><aside id=side></aside><main id=main><div class=empty>Loading…</div></main></div>
<script>
let S = null, view = 'screens', group = null, variant = null
const $ = id => document.getElementById(id)
const store = (k, v) => { try { v === undefined ? 0 : localStorage.setItem(k, v); return localStorage.getItem(k) } catch { return null } }
view = store('view') || 'screens'; group = store('group')

function groups() {
  const out = new Map()
  for (const s of S.shots) {
    const m = s.name.match(/^(.*?)(?:_(ar|en))?(?:_(light|dark))?$/)
    const g = out.get(m[1]) || { name: m[1], shots: [], keys: [] }
    g.shots.push(s)
    for (const k of s.keys) if (!g.keys.includes(k) && S.texts[k]) g.keys.push(k)
    out.set(m[1], g)
  }
  for (const g of out.values()) g.keys.sort((a, b) => S.order.indexOf(a) - S.order.indexOf(b))
  return [...out.values()]
}
const fieldStatus = (k, l) => (S.texts[k] && S.texts[k][l]) ? S.texts[k][l].status : null
function matches(k) {
  const q = $('q').value.trim().toLowerCase(), f = $('f').value, t = S.texts[k]
  if (q && !k.toLowerCase().includes(q) && !['ar', 'en'].some(l => t[l] && t[l].text.toLowerCase().includes(q))) return false
  if (f === 'all') return true
  return ['ar', 'en'].some(l => t[l] && t[l].status === f)
}
function counts(keys) {
  let d = 0, n = 0
  for (const k of keys) for (const l of ['ar', 'en']) if (S.texts[k] && S.texts[k][l]) { n++; if (S.texts[k][l].status === 'done') d++ }
  return [d, n]
}
function progress() {
  const [d, n] = counts(S.order)
  const ch = S.order.reduce((a, k) => a + ['ar', 'en'].filter(l => S.texts[k][l] && ['changed', 'new'].includes(S.texts[k][l].status)).length, 0)
  $('prog').textContent = `${d} of ${n} done · ${ch} changed in the files`
}

function grow(t) { t.style.height = 'auto'; t.style.height = (t.scrollHeight + 4) + 'px' }

function row(k) {
  const t = S.texts[k], r = document.createElement('div')
  r.className = 'row'; r.dataset.key = k
  const meta = document.createElement('div'); meta.className = 'meta'
  const code = document.createElement('code'); code.textContent = k; meta.append(code)
  const lines = document.createElement('span')
  lines.textContent = ['ar', 'en'].map(l => t[l] ? `app_${l}.arb:${t[l].line}` : `not in app_${l}.arb`).join(' · ')
  meta.append(lines)
  const on = S.shots.filter(s => s.keys.includes(k)).map(s => s.name)
  const where = document.createElement('span')
  if (on.length) {
    const names = [...new Set(on.map(n => n.replace(/(?:_(ar|en))?(?:_(light|dark))?$/, '')))]
    where.append('on: ')
    names.slice(0, 6).forEach((n, i) => {
      const a = document.createElement('a'); a.textContent = n; a.onclick = () => show('screens', n)
      if (i) where.append(', ')
      where.append(a)
    })
    if (names.length > 6) where.append(` +${names.length - 6}`)
  } else where.textContent = S.uses[k] ? 'no screen · code: ' + S.uses[k].join(', ') : 'no screen'
  meta.append(where)
  r.append(meta)
  const fields = document.createElement('div'); fields.className = 'fields'
  for (const l of ['ar', 'en']) {
    const box = document.createElement('div')
    const lab = document.createElement('div'); lab.className = 'lbl'
    lab.innerHTML = `<span>${l === 'ar' ? 'العربية' : 'English'}</span><span></span>`
    box.append(lab)
    const ta = document.createElement('textarea')
    ta.dir = l === 'ar' ? 'rtl' : 'ltr'; ta.dataset.key = k; ta.dataset.lang = l; ta.rows = 1
    if (t[l]) { ta.value = t[l].text; ta.className = t[l].status } else { ta.disabled = true; ta.placeholder = 'not in this file' }
    ta.oninput = () => { ta.classList.toggle('dirty', ta.value !== S.texts[k][l].text); grow(ta) }
    ta.onkeydown = e => {
      if (e.key === 'Enter' && !e.shiftKey && !e.isComposing) { e.preventDefault(); saveField(ta) }
      else if (e.key === 'Escape') { ta.value = S.texts[k][l].text; ta.classList.remove('dirty'); grow(ta); err(r, '') }
    }
    box.append(ta); fields.append(box)
  }
  r.append(fields)
  const e = document.createElement('div'); e.className = 'err'; r.append(e)
  return r
}
const err = (r, m) => { r.querySelector('.err').textContent = m }

async function saveField(ta) {
  const k = ta.dataset.key, l = ta.dataset.lang, r = ta.closest('.row')
  try {
    const res = await fetch('/api/save', { method: 'POST', headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ key: k, lang: l, text: ta.value }) })
    const d = await res.json()
    if (!d.ok) return err(r, d.error || 'Not saved')
    err(r, '')
    S.texts[k][l].text = ta.value; S.texts[k][l].status = 'done'
    ta.className = 'done'
    document.querySelectorAll(`textarea[data-key="${CSS.escape(k)}"][data-lang="${l}"]`).forEach(o => { if (o !== ta) { o.value = ta.value; o.className = 'done' } })
    progress(); side()
    const all = [...document.querySelectorAll('main textarea:not([disabled])')]
    const next = all[all.indexOf(ta) + 1]
    if (next) { next.focus(); next.setSelectionRange(next.value.length, next.value.length) }
  } catch (x) { err(r, 'Not saved: is texts_editor.py still running?') }
}

function side() {
  const el = $('side'); el.innerHTML = ''
  const all = document.createElement('a'); all.className = 'all' + (view === 'all' ? ' on' : '')
  const [d, n] = counts(S.order); all.innerHTML = `<span>All texts</span><small>${d}/${n}</small>`
  all.onclick = () => show('all'); el.append(all)
  for (const g of groups()) {
    const a = document.createElement('a'); a.className = view === 'screens' && g.name === group ? 'on' : ''
    const [gd, gn] = counts(g.keys)
    const name = document.createElement('span'); name.textContent = g.name
    const c = document.createElement('small'); c.textContent = `${gd}/${gn}`
    if (gn && gd === gn) c.style.color = 'var(--green)'
    a.append(name, c); a.onclick = () => show('screens', g.name); el.append(a)
  }
}

function show(v, g) {
  view = v; store('view', v)
  if (g) { group = g; variant = null; store('group', g) }
  $('vScreens').classList.toggle('on', view === 'screens'); $('vAll').classList.toggle('on', view === 'all')
  side(); render(); window.scrollTo(0, 0)
}

function render() {
  const main = $('main'); main.innerHTML = ''
  if (view === 'all') {
    const keys = S.order.filter(matches)
    const h = document.createElement('h2'); h.textContent = `All texts (${keys.length})`; main.append(h)
    const box = document.createElement('div'); box.className = 'rows'
    keys.forEach(k => box.append(row(k))); main.append(box)
  } else {
    const gs = groups(); const i = Math.max(0, gs.findIndex(x => x.name === group)); const g = gs[i]
    if (!g) { main.innerHTML = '<div class=empty>No screens yet: run tool/texts_map.py</div>'; return }
    group = g.name
    const wrap = document.createElement('div'); wrap.className = 'screen'
    const pic = document.createElement('div'); pic.className = 'pic'
    const vs = document.createElement('div'); vs.className = 'variants'
    const shot = g.shots.find(s => s.name === variant) || g.shots[0]
    for (const s of g.shots) {
      const b = document.createElement('button'); b.textContent = s.name.slice(g.name.length + 1) || 'this'
      b.className = s === shot ? 'on' : ''; b.onclick = () => { variant = s.name; render() }; vs.append(b)
    }
    const img = document.createElement('img'); img.src = '/shots/' + encodeURIComponent(shot.name) + '.png'
    img.onclick = () => window.open(img.src)
    const nav = document.createElement('div'); nav.className = 'nav'
    const prev = document.createElement('button'); prev.textContent = '◀ previous'; prev.onclick = () => gs[i - 1] && show('screens', gs[i - 1].name)
    const next = document.createElement('button'); next.textContent = 'next ▶'; next.onclick = () => gs[i + 1] && show('screens', gs[i + 1].name)
    nav.append(prev, next)
    pic.append(vs, img, nav)
    const rows = document.createElement('div'); rows.className = 'rows'
    const h = document.createElement('h2'); h.textContent = `${g.name}  (${i + 1} of ${gs.length})`; rows.append(h)
    const keys = g.keys.filter(matches)
    if (!keys.length) rows.append(Object.assign(document.createElement('div'), { className: 'empty', textContent: 'No text here (or none matches the search).' }))
    keys.forEach(k => rows.append(row(k)))
    wrap.append(pic, rows); main.append(wrap)
  }
  document.querySelectorAll('main textarea').forEach(grow)
}

// the files changed (here, or in an editor): the page follows, keeping a text being written
async function poll() {
  try {
    const d = await (await fetch('/api/state?v=' + encodeURIComponent(S ? S.version : ''))).json()
    if (!d.same) {
      const first = !S, keysBefore = S ? S.order.join() : ''
      S = d
      if (first || keysBefore !== S.order.join() || view === 'all') {
        const a = document.activeElement, focus = a && a.tagName === 'TEXTAREA' ? [a.dataset.key, a.dataset.lang, a.value, a.classList.contains('dirty')] : null
        if (first) show(view, group); else { side(); render() }
        if (focus) {
          const t = document.querySelector(`main textarea[data-key="${CSS.escape(focus[0])}"][data-lang="${focus[1]}"]`)
          if (t) { if (focus[3]) { t.value = focus[2]; t.classList.add('dirty') } t.focus() }
        }
      } else {
        document.querySelectorAll('main textarea').forEach(ta => {
          const f = S.texts[ta.dataset.key] && S.texts[ta.dataset.key][ta.dataset.lang]
          if (!f || ta.classList.contains('dirty')) return
          ta.value = f.text; ta.className = f.status; grow(ta)
        })
        side()
      }
      progress()
    }
  } catch (x) { $('prog').textContent = 'The editor is not running: start tool/texts_editor.py' }
  setTimeout(poll, 2000)
}
$('vScreens').onclick = () => show('screens'); $('vAll').onclick = () => show('all')
$('q').oninput = () => render(); $('f').onchange = () => render()
document.addEventListener('keydown', e => {
  if (view !== 'screens' || !e.altKey) return
  const gs = groups(), i = gs.findIndex(x => x.name === group)
  if (e.key === 'ArrowDown' && gs[i + 1]) show('screens', gs[i + 1].name)
  if (e.key === 'ArrowUp' && gs[i - 1]) show('screens', gs[i - 1].name)
})
poll()
</script>
"""

if __name__ == "__main__":
    status()  # the texts as they are now: what "changed in the file" is measured from
    server = ThreadingHTTPServer(("127.0.0.1", PORT), Handler)
    url = f"http://127.0.0.1:{PORT}"
    print(f"Talqin texts: {url}  (Ctrl+C to stop)")
    if "--no-browser" not in sys.argv:
        threading.Timer(0.5, lambda: webbrowser.open(url)).start()
    server.serve_forever()
