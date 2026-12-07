"""The cities a reader can pick for the prayers' times (the salah reminders), from GeoNames (CC BY 4.0, geonames.org):
every city of 15,000 people or more (not cities' districts), in every country, with its Arabic name where GeoNames has
one (the preferred one), and each country's Arabic name.

Downloads (put in a folder of their own): https://download.geonames.org/export/dump/cities15000.zip,
alternateNamesV2.zip and countryInfo.txt.

Writes assets/places/cities.json:
  {"countries": {"DZ": ["الجزائر", "Algeria"], ...},
   "cities": [["البليدة", "Blida", "DZ", 36.47, 2.828], ...]}   largest first; "" when there is no Arabic name

Run:  python3 -I tool/make_cities.py <geonames folder>
"""
import json
import re
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ARABIC = re.compile(r'^[ء-ي٠-٩ٰٱ \-‌]+$')  # Arabic letters only (no Persian, Urdu)


def main(folder: Path):
    cities = []
    with zipfile.ZipFile(folder / 'cities15000.zip') as z:
        for line in z.read('cities15000.txt').decode('utf-8').splitlines():
            f = line.split('\t')
            if f[7] in ('PPLX', 'PPLH', 'PPLQ', 'PPLW'):
                continue  # a city's district (Paris 04 Hôtel-de-Ville: Paris is there), or a place no longer lived in
            cities.append((int(f[0]), f[1], f[8], float(f[4]), float(f[5]), int(f[14] or 0)))
    countries = {}
    for line in (folder / 'countryInfo.txt').read_text(encoding='utf-8').splitlines():
        if line.startswith('#'):
            continue
        f = line.split('\t')
        countries[int(f[16])] = (f[0], f[4])  # geonameid -> (code, English name)
    wanted = {c[0] for c in cities} | set(countries)
    # each place's Arabic names: (rank, name), the best rank kept (preferred, then short, then any; never historic or
    # colloquial)
    best = {}
    with zipfile.ZipFile(folder / 'alternateNamesV2.zip') as z:
        with z.open('alternateNamesV2.txt') as f:
            for raw in f:
                line = raw.decode('utf-8')
                if '\tar\t' not in line:
                    continue
                g = line.rstrip('\n').split('\t')
                gid = int(g[1])
                if g[2] != 'ar' or gid not in wanted:
                    continue
                name = g[3].strip()
                if g[7] == '1' or g[6] == '1' or not ARABIC.match(name) or name.startswith('ولاية '):
                    continue
                rank = 0 if g[4] == '1' else 1 if g[5] == '1' else 2
                if gid not in best or rank < best[gid][0]:
                    best[gid] = (rank, name)
    out_countries = {code: [best.get(gid, (0, ''))[1], en] for gid, (code, en) in countries.items()}
    cities.sort(key=lambda c: -c[5])
    out = [[best.get(gid, (0, ''))[1], en, cc, round(lat, 3), round(lng, 3)] for gid, en, cc, lat, lng, _ in cities]
    dest = ROOT / 'assets' / 'places' / 'cities.json'
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_text(json.dumps({'countries': out_countries, 'cities': out}, ensure_ascii=False, separators=(',', ':')),
                    encoding='utf-8')
    named = sum(1 for c in out if c[0])
    print(f'{len(out)} cities ({named} with an Arabic name), {len(out_countries)} countries -> {dest}')


if __name__ == '__main__':
    main(Path(sys.argv[1]))
