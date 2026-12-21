"""A page to read and edit the app's texts (lib/l10n/app_ar.arb and app_en.arb), Arabic and English side by side,
served on this computer only. A text saved with Enter goes into its .arb line at once, and the next one is ready to
edit (Arabic, English, then the next line's Arabic); Shift+Enter is a new line, Esc puts the file's text back. The
page follows the files as they change (every 2 s).

  python3 tool/texts_editor.py <folder>    ->  http://127.0.0.1:8765  (another port: a number after it)

Reviewed: saved with Enter here (changed or not), until the text changes again; kept in <folder>/reviewed.json, every
save (with the text before it) in <folder>/edits.jsonl. The page opens on "To review": the lines not reviewed in both
languages (one saved there stays in view until another filter is chosen). Also marked, against the last commit (git):
new (not in it), changed (different from it). A save that drops a {placeholder} or leaves a brace open is refused (the
app would not build).
"""
import json
import os
import re
import subprocess
import sys
import threading
import time
import webbrowser
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlparse

ROOT = Path(__file__).resolve().parents[1]
L10N = Path(os.environ.get("TALQIN_L10N", ROOT / "lib/l10n"))  # another folder: tests on copies
FILES = {"ar": L10N / "app_ar.arb", "en": L10N / "app_en.arb"}  # ar: the template
if len(sys.argv) < 2 or sys.argv[1].isdigit() or sys.argv[1].startswith("-"):
    sys.exit("usage: python3 tool/texts_editor.py <folder for reviewed.json and edits.jsonl> [port] [--no-browser]")
KEEP = Path(sys.argv[1]).resolve()
KEEP.mkdir(parents=True, exist_ok=True)
PORT = next((int(a) for a in sys.argv[2:] if a.isdigit()), 8765)
EDITS, REVIEWED = KEEP / "edits.jsonl", KEEP / "reviewed.json"
LINE = re.compile(r'^(\s*)("(?:[^"\\]|\\.)*")\s*:\s*("(?:[^"\\]|\\.)*")(,?)\s*$')
lock = threading.Lock()


def parse(content):
    """key -> (line, text) of an .arb file's content: its texts (top level), not their @ notes."""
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


def texts(lang):
    return parse(FILES[lang].read_text(encoding="utf-8"))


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


def head():
    """The last commit's id ('' outside git)."""
    r = subprocess.run(["git", "-C", str(ROOT), "rev-parse", "HEAD"], capture_output=True, text=True)
    return r.stdout.strip()


_committed = {}


def committed(lang):
    """key -> text in the last commit (empty when the file is not in it)."""
    h = head()
    if (h, lang) not in _committed:
        path = FILES[lang].resolve()
        out = {}
        if path.is_relative_to(ROOT):
            r = subprocess.run(["git", "-C", str(ROOT), "show", f"HEAD:{path.relative_to(ROOT)}"], capture_output=True)
            if r.returncode == 0:
                out = {k: t for k, (_, t) in parse(r.stdout.decode("utf-8")).items()}
        if any(k[0] != h for k in _committed):  # a new commit: the old ones go
            _committed.clear()
        _committed[(h, lang)] = out
    return _committed[(h, lang)]


def version():
    return ":".join([head(), *(str(p.stat().st_mtime_ns) if p.exists() else "0" for p in (*FILES.values(), REVIEWED))])


def reviewed():
    """lang -> key -> the text as it was reviewed (saved with Enter here). The first time: from the old editor's
    status.json (the texts saved there), else from the saves logged."""
    if REVIEWED.exists():
        return json.loads(REVIEWED.read_text(encoding="utf-8"))
    out = {lang: {} for lang in FILES}
    old = KEEP / "status.json"
    if old.exists():
        for lang, d in json.loads(old.read_text(encoding="utf-8")).get("saved", {}).items():
            if lang in out:
                out[lang].update(d)
    elif EDITS.exists():
        for line in EDITS.read_text(encoding="utf-8").splitlines():
            e = json.loads(line)
            if e.get("lang") in out:
                out[e["lang"]][e["key"]] = e["after"]
    REVIEWED.write_text(json.dumps(out, ensure_ascii=False), encoding="utf-8")
    return out


def state():
    files = {lang: texts(lang) for lang in FILES}
    rev = reviewed()
    rows = {}
    for lang, d in files.items():
        base_of = committed(lang)
        for key, (line, text) in d.items():
            base = base_of.get(key)
            mark = "new" if base is None else "changed" if base != text else ""
            rows.setdefault(key, {})[lang] = {"line": line, "text": text, "mark": mark,
                                              "reviewed": rev.get(lang, {}).get(key) == text}
    order = sorted(rows, key=lambda k: (files["ar"].get(k, (10**9,))[0], files["en"].get(k, (10**9,))[0]))
    return {"version": version(), "rows": [{"key": k, **rows[k]} for k in order]}


def write(key, lang, old, new):
    """Puts the new text in its line of the .arb file (None: done, else why not)."""
    path = FILES[lang]
    lines = path.read_text(encoding="utf-8").split("\n")
    for i, line in enumerate(lines):
        m = LINE.match(line)
        if m and json.loads(m.group(2)) == key and json.loads(m.group(3)) == old:
            lines[i] = f"{m.group(1)}{m.group(2)}: {json.dumps(new, ensure_ascii=False)}{m.group(4)}"
            break
    else:
        return f"{key}: its line in {path.name} is not as expected (edit it there)."
    out = "\n".join(lines)
    if json.loads(out).get(key) != new:
        return "Not saved: the file would not read back the same."
    tmp = path.with_name(path.name + ".tmp")
    tmp.write_text(out, encoding="utf-8")
    os.replace(tmp, path)
    return None


def save(key, lang, new):
    with lock:
        cur = texts(lang).get(key)
        if not cur:
            return {"error": f"{key} is not in {FILES[lang].name} any more."}
        old = cur[1]
        if new != old:  # the same text: only marked reviewed
            why = problem(key, old, new) or write(key, lang, old, new)
            if why:
                return {"error": why}
            with EDITS.open("a", encoding="utf-8") as f:
                f.write(json.dumps({"at": time.strftime("%Y-%m-%d %H:%M:%S"), "key": key, "lang": lang, "before": old,
                                    "after": new}, ensure_ascii=False) + "\n")
        rev = reviewed()
        rev.setdefault(lang, {})[key] = new
        REVIEWED.write_text(json.dumps(rev, ensure_ascii=False), encoding="utf-8")
        return {"ok": True}


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def send(self, code, body, kind="application/json; charset=utf-8"):
        data = body.encode("utf-8")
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
            if parse_qs(url.query).get("v", [""])[0] == version():
                return self.send(200, '{"same": true}')
            try:
                return self.send(200, json.dumps(state(), ensure_ascii=False))
            except ValueError as e:  # a file that is not valid JSON (being edited elsewhere)
                return self.send(200, json.dumps({"broken": str(e)}))
        self.send(404, '{"error": "not here"}')

    def do_POST(self):
        # only this page (a page of another site cannot write the files)
        if self.headers.get("Origin") not in (None, f"http://127.0.0.1:{PORT}", f"http://localhost:{PORT}"):
            return self.send(403, '{"error": "not from this page"}')
        if urlparse(self.path).path != "/api/save":
            return self.send(404, '{"error": "not here"}')
        body = json.loads(self.rfile.read(int(self.headers.get("Content-Length", "0"))) or b"{}")
        key, lang, text = body.get("key"), body.get("lang"), body.get("text")
        if lang not in FILES or not isinstance(key, str) or not isinstance(text, str):
            return self.send(400, '{"error": "a key, a language and a text"}')
        self.send(200, json.dumps(save(key, lang, text), ensure_ascii=False))


PAGE = r"""<!doctype html><html lang=en><meta charset=utf-8><meta name=viewport content="width=device-width,initial-scale=1">
<title>Talqin app texts</title>
<style>
*{box-sizing:border-box}body{margin:0;font:14px/1.5 system-ui,sans-serif;background:#f3f6f4;color:#1d2a24}
header{position:sticky;top:0;z-index:5;display:flex;flex-wrap:wrap;gap:8px;align-items:center;padding:10px 16px;background:#0b6b4f;color:#fff}
header h1{font-size:16px;margin:0 8px 0 0}header input,header button{font:inherit;padding:5px 10px;border-radius:8px;border:1px solid #ffffff55}
header input{width:240px}header button{background:#ffffff22;color:#fff;cursor:pointer}header button.on{background:#fff;color:#0b6b4f}
#count{font-size:12.5px;opacity:.9;margin-inline-start:auto}
main{max-width:1400px;margin:0 auto;padding:12px 16px 60px}
.row{display:grid;grid-template-columns:200px 1fr 1fr;gap:10px;align-items:start;padding:8px 0;border-bottom:1px solid #e3eae6}
.key{font:12px/1.4 ui-monospace,monospace;color:#5f6f68;word-break:break-all;padding-top:8px}.key small{display:block;color:#98a7a0}
.cell{position:relative}
textarea{display:block;width:100%;font:15px/1.6 system-ui,sans-serif;padding:6px 9px;border:1px solid #dde5e1;border-radius:9px;background:#fff;resize:vertical;field-sizing:content;min-height:38px}
textarea[dir=rtl]{font-size:16px}
textarea:focus{outline:2px solid #2b6cd4;border-color:transparent}
.new textarea{background:#e8f0fe;border-color:#2b6cd4}.changed textarea{background:#fff2df;border-color:#e8890c}
.dirty textarea{border:1px dashed #2b6cd4}
.tag{position:absolute;top:-8px;inset-inline-end:8px;font-size:10.5px;font-weight:700;padding:0 6px;border-radius:6px;color:#fff}
.new .tag{background:#2b6cd4}.changed .tag{background:#e8890c}
.reviewed textarea{background:#e6f6ec;border-color:#1f9d5c}.reviewed .tag{background:#1f9d5c}
.err{color:#c62828;font-size:12px}
.legend span{display:inline-block;padding:0 7px;border-radius:6px;font-size:12px;margin-inline-start:4px}
#broken{background:#c62828;color:#fff;padding:10px 16px;display:none}
</style>
<header><h1>App texts</h1>
<input id=q placeholder="Search a word or a key">
<button data-f=todo class=on>To review</button><button data-f=done>Reviewed</button><button data-f=marked>New and changed</button><button data-f=all>All</button>
<span class=legend><span style="background:#1f9d5c">reviewed</span> (saved with Enter) · <span style="background:#2b6cd4">new</span><span style="background:#e8890c">changed</span> since the last commit</span>
<span id=count></span></header>
<div id=broken></div>
<main id=list></main>
<script>
let data = null, ver = '', filter = 'todo'
const stay = new Set()  // saved now: kept in view under "To review" until another filter is chosen
const $ = s => document.querySelector(s), list = $('#list')
const esc = s => s.replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]))
function cell(r, lang) {
  const t = r[lang]
  if (!t) return `<div class=cell><div class=err>missing in app_${lang}.arb</div></div>`
  const tag = t.reviewed ? '<span class=tag>reviewed</span>' : t.mark ? `<span class=tag>${t.mark}</span>` : ''
  return `<div class="cell ${t.mark}${t.reviewed ? ' reviewed' : ''}" data-key="${esc(r.key)}" data-lang=${lang}>${tag}` +
    `<textarea dir=${lang === 'ar' ? 'rtl' : 'ltr'} rows=1>${esc(t.text)}</textarea><div class=err></div></div>`
}
function draw() {
  if (!data) return
  const q = $('#q').value.trim().toLowerCase()
  let html = '', shown = 0, marked = 0, done = 0
  for (const r of data.rows) {
    const m = (r.ar && r.ar.mark) || (r.en && r.en.mark)
    const d = (!r.ar || r.ar.reviewed) && (!r.en || r.en.reviewed)  // both languages reviewed
    if (m) marked++
    if (d) done++
    if (filter === 'marked' && !m) continue
    if (filter === 'done' && !d) continue
    if (filter === 'todo' && d && !stay.has(r.key)) continue
    if (q && ![r.key, r.ar && r.ar.text, r.en && r.en.text].some(x => x && x.toLowerCase().includes(q))) continue
    const lines = ['ar', 'en'].filter(l => r[l]).map(l => `${l} ${r[l].line}`).join(' · ')
    html += `<div class=row><div class=key>${esc(r.key)}<small>${lines}</small></div>${cell(r, 'ar')}${cell(r, 'en')}</div>`
    shown++
  }
  list.innerHTML = html || '<p>Nothing here.</p>'
  $('#count').textContent = `${shown} shown · ${done} reviewed · ${data.rows.length - done} to review · ${marked} new or changed`
}
async function load(next) {
  if (list.querySelector('.dirty')) return  // not while a text is being edited
  const r = await fetch('/api/state?v=' + ver).then(r => r.json()).catch(() => null)
  if (!r || r.same) return
  $('#broken').style.display = r.broken ? 'block' : 'none'
  if (r.broken) { $('#broken').textContent = 'A file could not be read: ' + r.broken; return }
  const c = document.activeElement && document.activeElement.closest('.cell'), at = next || c && [c.dataset.key, c.dataset.lang]
  data = r; ver = r.version; draw()
  if (at) {
    const t = list.querySelector(`.cell[data-key="${CSS.escape(at[0])}"][data-lang=${at[1]}] textarea`)
    if (t) { t.focus(); if (next) { t.setSelectionRange(t.value.length, t.value.length); t.scrollIntoView({ block: 'center' }) } }
  }
}
const original = c => data.rows.find(x => x.key === c.dataset.key)[c.dataset.lang].text
list.addEventListener('input', e => { const c = e.target.closest('.cell'); c.classList.toggle('dirty', e.target.value !== original(c)) })
list.addEventListener('keydown', async e => {
  const c = e.target.closest('.cell')
  if (!c || e.target.tagName !== 'TEXTAREA') return
  if (e.key === 'Escape') { e.target.value = original(c); c.classList.remove('dirty'); c.querySelector('.err').textContent = ''; return }
  if (e.key !== 'Enter' || e.shiftKey || e.isComposing) return
  e.preventDefault()
  const r = await fetch('/api/save', { method: 'POST', headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ key: c.dataset.key, lang: c.dataset.lang, text: e.target.value }) })
    .then(r => r.json()).catch(() => ({ error: 'Not saved: is texts_editor.py still running?' }))
  if (r.error) { c.querySelector('.err').textContent = r.error; return }
  stay.add(c.dataset.key)
  // on to the next text: this key's English after its Arabic, then the next key's Arabic
  const all = [...list.querySelectorAll('textarea')], n = all[all.indexOf(e.target) + 1], nc = n && n.closest('.cell')
  c.classList.remove('dirty'); e.target.blur(); ver = ''; load(nc ? [nc.dataset.key, nc.dataset.lang] : null)
})
document.querySelectorAll('header button[data-f]').forEach(b => b.onclick = () => {
  filter = b.dataset.f; stay.clear()
  document.querySelectorAll('header button[data-f]').forEach(x => x.classList.toggle('on', x === b))
  draw()
})
$('#q').oninput = draw
load(); setInterval(load, 2000)
</script>
"""

if __name__ == "__main__":
    server = ThreadingHTTPServer(("127.0.0.1", PORT), Handler)
    url = f"http://127.0.0.1:{PORT}"
    print(f"Talqin app texts: {url}  (Ctrl+C to stop)")
    if "--no-browser" not in sys.argv:
        threading.Timer(0.5, lambda: webbrowser.open(url)).start()
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
