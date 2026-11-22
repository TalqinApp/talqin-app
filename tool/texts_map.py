"""Which line of lib/l10n/app_ar.arb and app_en.arb shows where: every screen of the screen test as a picture, with the
texts on it and their lines; then every text, with the screens it is on (or, on none, where the code uses it).

  TALQIN_TEXTS=1 TALQIN_TEST_DATA=assets/riwayat/warsh TALQIN_SHOTS=<folder>/shots flutter test test/screens_test.dart
  python3 tool/texts_map.py <folder>          ->  <folder>/index.html, and map.json for tool/texts_editor.py
"""
import html
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
out = Path(sys.argv[1]).resolve()
shots = out / "shots"


def arb(name):
    """key -> (line, text) of an .arb file (its texts only, not their @ notes)."""
    lines = (ROOT / "lib/l10n" / name).read_text(encoding="utf-8").split("\n")
    data = json.loads("\n".join(lines))
    found = {}
    for i, line in enumerate(lines, 1):
        m = re.match(r'\s*"([^"@][^"]*)":', line)
        if m and m.group(1) in data and isinstance(data[m.group(1)], str):
            found.setdefault(m.group(1), (i, data[m.group(1)]))
    return found


AR, EN = arb("app_ar.arb"), arb("app_en.arb")
SEP = r"[\s·,.:;!?،؛()\[\]«»\"'…/|-]"


def branches(text):
    """An ICU text's forms ({n, plural, =1{...} other{...}}): each one, with # and {x} left as they are."""
    m = re.search(r"\{(\w+),\s*(plural|select),", text)
    if not m:
        return [text]
    depth, i, start = 0, m.start(), m.start()
    while i < len(text):
        depth += {"{": 1, "}": -1}.get(text[i], 0)
        if depth == 0:
            break
        i += 1
    inner = text[m.end():i]
    forms, k = [], 0
    while k < len(inner):
        b = inner.find("{", k)
        if b < 0:
            break
        d, j = 0, b
        while j < len(inner):
            d += {"{": 1, "}": -1}.get(inner[j], 0)
            if d == 0:
                break
            j += 1
        forms.append(inner[b + 1:j])
        k = j + 1
    return [x for f in forms for x in branches(text[:start] + f + text[i + 1:])][:12]


def pattern(text):
    """A regex for a text as it shows (its {placeholders} and # any words), and how many letters of it are fixed."""
    parts = re.split(r"(\{\w+\}|#)", text)
    fixed = "".join(p for p in parts if not re.fullmatch(r"\{\w+\}|#", p))
    rx = "".join("(.+?)" if re.fullmatch(r"\{\w+\}|#", p) else re.escape(p) for p in parts)
    return rx, len(fixed.strip())


MATCHERS = []  # (key, lang, regex, fixed letters)
for lang, d in (("ar", AR), ("en", EN)):
    for key, (_, text) in d.items():
        for form in branches(text):
            rx, fixed = pattern(form)
            if fixed >= 2:
                MATCHERS.append((key, lang, re.compile(rx, re.S), fixed, form))


def keys_in(s):
    """The texts a string on the screen is made of: the whole of it, or a part of it set apart (a sentence in a longer
    one, a name between dots), a short text only whole; a text found only inside another one found there (Sign in in
    "Have an account? Sign in") is not counted."""
    spans = []
    for key, lang, rx, fixed, form in MATCHERS:
        if rx.fullmatch(s.strip()):
            spans.append((key, lang, 0, len(s)))
            continue
        for m in rx.finditer(s):
            before = s[m.start() - 1] if m.start() > 0 else " "
            after = s[m.end()] if m.end() < len(s) else " "
            if fixed >= 12 or (re.match(SEP, before) and re.match(SEP, after)):
                spans.append((key, lang, m.start(), m.end()))
                break
    return {(k, l) for k, l, a, b in spans
            if not any(a2 <= a and b <= b2 and (b2 - a2) > (b - a) for _, l2, a2, b2 in spans if l2 == l)}


def uses(key):
    """Where the code uses a text (file:line), for the texts on no screen."""
    r = subprocess.run(["grep", "-rn", "--include=*.dart", rf"\b{key}\b", "lib"], cwd=ROOT, capture_output=True,
                       text=True)
    return [line.split(":")[0] + ":" + line.split(":")[1] for line in r.stdout.splitlines()
            if "/l10n/" not in line][:6]


seen = {}  # key -> [shots]
pages = []
for png in sorted(shots.glob("*.png")):
    name = png.stem
    tj = shots / f"{name}.texts.json"
    texts = json.loads(tj.read_text(encoding="utf-8")) if tj.exists() else []
    found = set()
    for s in texts:
        found |= keys_in(s)
    langs = [l for _, l in found]
    lang = "ar" if langs.count("ar") >= langs.count("en") else "en"
    keys = sorted({k for k, l in found if l == lang}, key=lambda k: (AR if lang == "ar" else EN)[k][0])
    for k in keys:
        seen.setdefault(k, []).append(name)
    pages.append((name, lang, keys))

AR_PATH, EN_PATH = ROOT / "lib/l10n/app_ar.arb", ROOT / "lib/l10n/app_en.arb"
e = html.escape


def lines_cell(k):
    a, b = AR.get(k), EN.get(k)
    ar = f'<a href="vscode://file/{AR_PATH}:{a[0]}">ar {a[0]}</a>' if a else "—"
    en = f'<a href="vscode://file/{EN_PATH}:{b[0]}">en {b[0]}</a>' if b else "—"
    return f"<td class=n>{ar}</td><td class=n>{en}</td>"


def row(k):
    a, b = AR.get(k, (0, "")), EN.get(k, (0, ""))
    return (f'<tr><td class=k>{e(k)}</td>{lines_cell(k)}<td dir=rtl class=t>{e(a[1])}</td>'
            f'<td class=t>{e(b[1])}</td></tr>')


css = """body{font-family:system-ui,sans-serif;margin:0;background:#f4f6f5;color:#1d2a24}
header{padding:16px 20px;background:#0b6b4f;color:#fff}header a{color:#d9f5ea}
.shot{display:flex;gap:20px;padding:18px 20px;border-bottom:1px solid #dde5e1;background:#fff;margin:10px}
.shot img{width:300px;height:auto;border:1px solid #ccd;border-radius:10px;flex:none;align-self:flex-start}
h2{margin:0 0 8px;font-size:17px}table{border-collapse:collapse;font-size:13px;width:100%}
td,th{border-bottom:1px solid #eef2f0;padding:4px 6px;vertical-align:top;text-align:start}
.k{font-family:monospace;color:#555}.n{white-space:nowrap}.t{max-width:380px}
nav{columns:4;font-size:12px;padding:10px 20px;background:#fff;margin:10px}nav a{display:block}
@media(max-width:800px){.shot{flex-direction:column}.shot img{width:100%}nav{columns:2}}"""
parts = [f"<!doctype html><meta charset=utf-8><title>Talqin texts map</title><style>{css}</style>",
         "<header><h1>Talqin: which .arb line is where</h1>"
         f"<p>{len(pages)} screens · {len(seen)} of {len(AR)} texts seen on them · "
         "line links open VS Code at the line · <a href=#all>every text</a></p></header><nav>"]
parts += [f'<a href="#{e(n)}">{e(n)} ({len(k)})</a>' for n, _, k in pages]
parts.append("</nav>")
for name, lang, keys in pages:
    parts.append(f'<section class=shot id="{e(name)}"><a href="shots/{e(name)}.png"><img loading=lazy '
                 f'src="shots/{e(name)}.png"></a><div><h2>{e(name)}</h2><table>'
                 "<tr><th>key</th><th>ar</th><th>en</th><th>Arabic</th><th>English</th></tr>"
                 + "".join(row(k) for k in keys) + "</table></div></section>")
parts.append('<section class=shot id=all style="display:block"><h2>Every text: the screens it is on, or where the '
             'code uses it</h2><table><tr><th>key</th><th>ar</th><th>en</th><th>Arabic</th><th>English</th>'
             "<th>where</th></tr>")
for k in sorted(AR, key=lambda k: AR[k][0]):
    where = (" ".join(f'<a href="#{e(n)}">{e(n)}</a>' for n in seen[k][:8]) if k in seen
             else "<i>no screen:</i> " + e(", ".join(uses(k))))
    parts.append(row(k)[:-5] + f"<td>{where}</td></tr>")
parts.append("</table></section>")
(out / "index.html").write_text("\n".join(parts), encoding="utf-8")
(out / "map.json").write_text(json.dumps({"shots": [{"name": n, "lang": l, "keys": k} for n, l, k in pages]},
                                         ensure_ascii=False), encoding="utf-8")
print(f"{out / 'index.html'}: {len(pages)} screens, {len(seen)} of {len(AR)} texts seen")
