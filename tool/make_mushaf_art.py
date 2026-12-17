#!/usr/bin/env python3
"""The dashboard's drawing, Talqin's own: an open Mushaf on its stand, a mosque behind (clear elsewhere: the card's green
shows). Drawn as an SVG, made a picture with Chrome and kept small with ImageMagick: assets/art/mushaf.webp.

    python tool/make_mushaf_art.py
"""
import os
import random
import subprocess
import tempfile

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'assets', 'art', 'mushaf.webp')

def bez(p,u):
    a,b,c,d=p;m=1-u
    return tuple(m**3*a[i]+3*m*m*u*b[i]+3*m*u*u*c[i]+u**3*d[i] for i in (0,1))
B=[(110,121),(142,126),(196,138),(213,167)]   # the page's far edge, from outside to the spine
F=[(92,156),(128,166),(194,188),(213,227)]    # its near edge
def at(u,v):
    b,f=bez(B,u),bez(F,u); return tuple(b[i]+(f[i]-b[i])*v for i in (0,1))
fmt=lambda ps:' '.join(f'{x:.1f},{y:.1f}' for x,y in ps)
N=24
def patch(u0,u1,v0,v1):
    us=[u0+(u1-u0)*k/N for k in range(N+1)]
    return fmt([at(u,v0) for u in us]+[at(u,v1) for u in reversed(us)])
def line(u0,u1,v,n=8):
    return 'M'+' L'.join(f'{x:.1f},{y:.1f}' for x,y in [at(u0+(u1-u0)*k/n,v) for k in range(n+1)])
def page(seed):
    random.seed(seed); o=[]
    o.append(f'<polygon points="{patch(0,1,0,1)}" fill="url(#pg)"/>')
    o.append(f'<polygon points="{patch(.13,.93,.07,.93)}" fill="#4d8f70"/>')
    o.append(f'<polygon points="{patch(.155,.905,.11,.89)}" fill="#e9dcae"/>')
    o.append(f'<polygon points="{patch(.17,.89,.135,.865)}" fill="#fbf8ee"/>')
    for k in range(9):                                # the text: only strokes, no letters
        v=.2+k*.0755; u=.2
        while u<.86:
            w=min(random.uniform(.05,.13),.865-u)
            o.append(f'<path d="{line(u,u+w,v)}" stroke="#5c6258" stroke-width="1.5" stroke-linecap="round" fill="none" opacity=".8"/>')
            u+=w+.026
    return '\n'.join(o)
def half(seed):
    f=[bez(F,k/N) for k in range(N+1)]
    low=[(72,166),(112,182),(186,206),(213,240)]
    l=[bez(low,k/N) for k in range(N+1)]
    edges=''
    for j in (1,2,3,4):                               # the leaves seen from the front
        q=j/5; pts=[(f[k][0]+(l[k][0]-f[k][0])*q, f[k][1]+(l[k][1]-f[k][1])*q) for k in range(N+1)]
        edges+=f'<polyline points="{fmt(pts)}" fill="none" stroke="#8d7c58" stroke-width=".7" opacity=".55"/>'
    return f'''
<path d="M90,127 L60,166 Q59,170 62,172 L213,259 L213,232 Z" fill="url(#wood)"/>
<path d="M60,167 L213,250 L213,261 L61,173 Q58,171 60,167 Z" fill="#6f4a27"/>
<path d="M60,167 L213,250" stroke="#b98a55" stroke-width="1.2" fill="none"/>
<path d="M98,124 L68,167 Q120,188 170,212 Q200,226 213,249 L213,232 Z" fill="#0d4a35"/>
<path d="M68,167 Q120,188 170,212 Q200,226 213,249" stroke="#c9a85c" stroke-width="1" fill="none" opacity=".8"/>
<polygon points="110,121 92,156 72,166 95,129" fill="url(#side)"/>
<polygon points="{fmt(f+l[::-1])}" fill="url(#leaf)"/>{edges}
{page(seed)}
<polygon points="{patch(.8,1,0,1)}" fill="url(#fold)"/>'''
leg='''
<path d="M166,230 L196,247 L99,291 Q90,293 88,287 Q87,283 91,280 Z" fill="#6b4725"/>
<path d="M186,238 L213,252 L213,259 L110,306 L95,306 Q91,303 95,299 Z" fill="url(#leg)"/>
<path d="M186,238 L95,299" stroke="#c09260" stroke-width="1.3" fill="none"/>'''
def dome(cx,base,w,h):
    r=w/2;t=base-h
    return f'M{cx-r},{base} L{cx-r},{t+h*.52} Q{cx-r*1.02},{t+h*.30} {cx-r*.45},{t+h*.17} Q{cx-r*.12},{t+h*.1} {cx},{t} Q{cx+r*.12},{t+h*.1} {cx+r*.45},{t+h*.17} Q{cx+r*1.02},{t+h*.30} {cx+r},{t+h*.52} L{cx+r},{base} Z'
def minaret(cx):
    return f'M{cx-7},250 L{cx-7},66 L{cx-10},62 L{cx-10},57 L{cx-7},55 Q{cx-12},42 {cx},28 Q{cx+12},42 {cx+7},55 L{cx+10},57 L{cx+10},62 L{cx+7},66 L{cx+7},250 Z'
svg=f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 426 340" width="852" height="680">
<!-- Talqin's drawing for the dashboard: an open Mushaf on its stand (strokes for the text: no letters). -->
<defs>
<linearGradient id="pg" x1="0" x2="1"><stop offset="0" stop-color="#f3ecd9"/><stop offset=".5" stop-color="#fffdf6"/><stop offset="1" stop-color="#eee5cf"/></linearGradient>
<linearGradient id="side" x1="0" x2="1"><stop offset="0" stop-color="#d9ccab"/><stop offset="1" stop-color="#f7f1e2"/></linearGradient>
<linearGradient id="leaf" x1="0" x2="1"><stop offset="0" stop-color="#d8caa6"/><stop offset="1" stop-color="#9c8a63"/></linearGradient>
<linearGradient id="wood" x1="0" x2="1"><stop offset="0" stop-color="#b07d48"/><stop offset="1" stop-color="#7d5530"/></linearGradient>
<linearGradient id="leg" x1="1" x2="0" y1="0" y2="1"><stop offset="0" stop-color="#6a4625"/><stop offset="1" stop-color="#a77744"/></linearGradient>
<linearGradient id="fold" x1="0" x2="1"><stop offset="0" stop-color="#6b5a35" stop-opacity="0"/><stop offset="1" stop-color="#6b5a35" stop-opacity=".38"/></linearGradient>
<radialGradient id="glow"><stop offset="0" stop-color="#9ff0c4" stop-opacity=".42"/><stop offset="1" stop-color="#9ff0c4" stop-opacity="0"/></radialGradient>
<radialGradient id="shadow"><stop offset="0" stop-color="#00261a" stop-opacity=".5"/><stop offset="1" stop-color="#00261a" stop-opacity="0"/></radialGradient>
<linearGradient id="far" x1="0" x2="0" y1="0" y2="1"><stop offset="0" stop-color="#00402c" stop-opacity=".38"/><stop offset="1" stop-color="#00402c" stop-opacity="0"/></linearGradient>
<radialGradient id="floor"><stop offset="0" stop-color="#a6f0c9" stop-opacity=".2"/><stop offset="1" stop-color="#a6f0c9" stop-opacity="0"/></radialGradient>
</defs>
<ellipse cx="213" cy="118" rx="205" ry="118" fill="url(#glow)"/>
<g fill="url(#far)">
<path d="{dome(213,235,130,208)}"/><path d="{minaret(113)}"/><path d="{minaret(313)}"/>
<path d="{dome(66,235,56,166)}"/><path d="{dome(360,235,56,166)}"/></g>
<ellipse cx="213" cy="296" rx="200" ry="40" fill="url(#floor)"/>
<ellipse cx="213" cy="300" rx="140" ry="17" fill="url(#shadow)"/>
<g>{leg}</g><g transform="matrix(-1 0 0 1 426 0)">{leg}</g>
<g>{half(3)}</g>
<g transform="matrix(-1 0 0 1 426 0)">{half(8)}</g>
<path d="M206,242 L213,238 L220,242 L219,247 L213,252 L207,247 Z" fill="#0d4a35"/>
<path d="M199,243 L213,251 L227,243 L229,250 L213,262 L197,250 Z" fill="#8a5f36"/>
</svg>'''

os.makedirs(os.path.dirname(OUT), exist_ok=True)
with tempfile.TemporaryDirectory() as d:
    with open(f'{d}/p.html', 'w') as f:
        f.write(f'<body style="margin:0;background:transparent">{svg}</body>')
    subprocess.run(['google-chrome', '--headless=new', f'--user-data-dir={d}/profile', '--default-background-color=00000000',
                    '--hide-scrollbars', '--window-size=852,680', f'--screenshot={d}/raw.png', f'file://{d}/p.html'],
                   check=True, capture_output=True)
    # its clearness kept nearly whole: less, and the glow shows rings
    subprocess.run(['convert', f'{d}/raw.png', '-strip', '-resize', '640x', '-define', 'webp:alpha-quality=85',
                    '-define', 'webp:method=6', '-quality', '75', OUT], check=True)
print(os.path.getsize(OUT), 'bytes')
