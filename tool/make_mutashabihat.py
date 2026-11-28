"""The mutashabihat (similar ayahs a hafiz confuses) for the app, in Warsh numbering: assets/mutashabihat.json.

Source: Waqar144/Quran_Mutashabihat_Data (CC0 1.0), based on the work of Qari Idrees Al Asim; its numbers are absolute
Hafs ayahs counted from 0 (0 = 1:1, 6235 = 114:6). Each is turned into the Warsh ayah(s) covering it with the app's own
Warsh-to-Hafs map (assets/tafsir/warsh_hafs.json, tool/make_tafsir.py), every one checked against the app's text.
Pairs are made two-way (A like B: B like A), so an ayah shows its similar ones whichever side the source wrote them on.

Run:  python3 -I tool/make_mutashabihat.py <mutashabiha_data.json> [commit]
      (the file from https://github.com/Waqar144/Quran_Mutashabihat_Data, at the commit given)

Writes {"source": ..., "groups": [{"src": ["2:2"], "muts": [["8:3"], ["27:3"]], "ctx": 2}, ...]}: one group for each
ayah (or run of ayahs) that has similar ones, in the Mushaf's order; ctx: the next ayah's first words show with it.
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MAP = ROOT / "assets/tafsir/warsh_hafs.json"
QURAN = ROOT / "assets/riwayat/warsh/quran.json"
OUT = ROOT / "assets/mutashabihat.json"
HAFS_AYAHS = 6236


def flat(v):
    """A source value (a number, a list, or {"ayah": ...}) as its numbers."""
    if v is None:
        return []
    if isinstance(v, bool):
        raise ValueError(f"not an ayah: {v!r}")
    if isinstance(v, int):
        return [v]
    if isinstance(v, list):
        return [x for y in v for x in flat(y)]
    if isinstance(v, dict):
        return flat(v.get("ayah"))
    raise ValueError(f"not an ayah: {v!r}")


def main(source, commit="?"):
    warsh_hafs = json.loads(MAP.read_text(encoding="utf-8"))  # sura -> Warsh ayah -> [Hafs ayahs]
    words = json.loads(QURAN.read_text(encoding="utf-8"))["words"]  # [text, sura, ayah]
    in_text = {(s, a) for _, s, a in words}

    # Hafs ayahs in each surah (each one is in some Warsh ayah, but for Al-Fatiha's basmala, Hafs 1:1); the map lists
    # only the ayahs numbered otherwise (as tafsir.dart reads it): another keeps its number
    warsh_count = {}
    for _, s, a in words:
        warsh_count[s] = max(warsh_count.get(s, 0), a)
    hafs_count, to_warsh = {}, {}
    for s in range(1, 115):
        listed = warsh_hafs.get(str(s), {})
        for a in range(1, warsh_count[s] + 1):
            for h in listed.get(str(a), [a]):
                to_warsh.setdefault((s, h), []).append(a)
                hafs_count[s] = max(hafs_count.get(s, 0), h)
    to_warsh[(1, 1)] = [0]  # the basmala, Warsh's ayah 0 of Al-Fatiha
    starts, n = {}, 0
    for s in range(1, 115):
        starts[s] = n
        n += hafs_count[s]
    if n != HAFS_AYAHS:
        raise SystemExit(f"the map counts {n} Hafs ayahs, not {HAFS_AYAHS}")

    def hafs(i):
        if not 0 <= i < HAFS_AYAHS:
            raise SystemExit(f"Hafs ayah {i} out of range")
        s = max(x for x in starts if starts[x] <= i)
        return s, i - starts[s] + 1

    def block(numbers):
        """Hafs absolute numbers -> the Warsh ayahs covering them, in order ("2:2", ...)."""
        out = []
        for i in numbers:
            s, h = hafs(i)
            for a in sorted(to_warsh[(s, h)]):
                if (s, a) not in in_text:
                    raise SystemExit(f"{s}:{a} (Hafs {s}:{h}) is not in the app's text")
                if (s, a) not in out:
                    out.append((s, a))
        return tuple(out)

    data = json.loads(Path(source).read_text(encoding="utf-8"))
    entries = [e for group in (data.values() if isinstance(data, dict) else [data]) for e in group]
    similar, ctx, kept = {}, {}, 0
    for e in entries:
        src = block(flat(e["src"]))
        for m in e.get("muts", []):
            mut = block(flat(m))
            if not src or not mut or mut == src:  # two Hafs ayahs one Warsh ayah: the same, not similar
                continue
            similar.setdefault(src, set()).add(mut)
            similar.setdefault(mut, set()).add(src)
            kept += 1
            if e.get("ctx"):
                ctx[src] = ctx[mut] = max(ctx.get(src, 0), int(e["ctx"]))

    key = lambda b: [f"{s}:{a}" for s, a in b]  # noqa: E731
    groups = [{"src": key(b), "muts": [key(m) for m in sorted(similar[b])], **({"ctx": ctx[b]} if b in ctx else {})}
              for b in sorted(similar)]
    OUT.write_text(json.dumps({
        "source": f"Waqar144/Quran_Mutashabihat_Data@{commit} (CC0 1.0), Hafs numbering mapped to Warsh",
        "groups": groups,
    }, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    print(f"{len(entries)} source entries, {kept} pairs kept, {len(groups)} groups -> {OUT.relative_to(ROOT)} "
          f"({OUT.stat().st_size // 1024} KB)")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        raise SystemExit(__doc__)
    main(*sys.argv[1:3])
