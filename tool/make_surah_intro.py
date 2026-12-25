#!/usr/bin/env python3
"""The surahs' introductions (lib/ui/surah_info.dart): their names, Makki or Madani, the order they came down in, their goal
and their virtues, from Tafsir Center's database (tafsir.net, CC BY 4.0: the surah_content and surah_stats tables of
https://huggingface.co/datasets/tafsircenter/tafsir-mcp-data). Copied, never written: each text is taken whole from
the database (only its reference marks ¬...¥ left out), and the tool stops if a part is not where it should be.

The virtues are a hadith study (each hadith, where it is reported, its narrators, its grade). Kept: the hadiths the
study says al-Bukhari or Muslim reported, and those whose grade says sahih or hasan with no word of weakness (nor
mursal, mawquf or maqtu'); a hadith in doubt is left out. Shown: the hadith's text and who reported it (al-Bukhari,
Muslim) or its grade, under the study's heading.

  tool/make_surah_intro.py <quran.db> [review.txt]   ->  assets/learn/surahs.json (and every hadith, kept or not)
"""
import json
import re
import sqlite3
import sys
from pathlib import Path

WEAK = ['ضعيف', 'ضعّف', 'ضعف', 'واه', 'منكر', 'موضوع', 'لا يصح', 'لا يثبت', 'باطل', 'شاذ', 'مجهول', 'متروك', 'كذاب',
        'لا أصل', 'معضل', 'منقطع', 'مرسل', 'موقوف', 'مقطوع', 'مضطرب', 'معلول', 'لم أقف']
GOOD = ['صحيح', 'حسن']


def clean(text):
    """The text without its reference marks (¬...¥) and carriage returns; spaces as they are otherwise."""
    text = re.sub(r'¬[^¥]*¥', '', text.replace('\r', ''))
    return re.sub(r'[ \t]+\n', '\n', re.sub(r'[ \t]{2,}', ' ', text)).strip()


def names(info, sura):
    """Its names, as the study lists them first, each list under its own label: the names from the Prophet or his
    companions (أسماؤها التوقيفية, or اسمها التوقيفي for one), then the others (الاجتهادية)."""
    lines = [l.strip() for l in info.replace('\r', '').split('\n')]
    out = []
    for i, line in enumerate(lines[:12]):  # the summary, before the study itself
        # the summary's labels (اسمها التوقيفي:), or the study's own (*اسمها التوقيفي*) where there is no summary
        m = re.match(r'^\*?((أسماؤها|اسمها) (التوقيفية|التوقيفي|الاجتهادية|الاجتهادي))(:|\*)$', line)
        if m:
            label = m.group(1)
            if any(x['label'] == label for x in out):
                continue
            value = lines[i + 1] if i + 1 < len(lines) else ''
            if not value or re.match(r'^\*?(أسماؤها|اسمها) ', value) or '¬' in value or len(value) > 300 \
                    or value.startswith('-'):
                print(f'surah {sura}: no list after {line} (the study itself: left out)', file=sys.stderr)
                continue
            out.append({'label': label, 'names': clean(value)})
    return out


# their other books (al-Bukhari's القراءة خلف الإمام, الأدب المفرد...) are not their Sahihs
OTHER_BOOK = r'(أيضًا |أيضا )?في (القراءة خلف الإمام|الأدب المفرد|التاريخ|خلق أفعال العباد|رفع اليدين|جزء)'


def sahih(takhrij):
    """Which of the two Sahihs the study says reported it: its lines «أخرجه البخاري ...», «وأخرجه مسلم ...»."""
    books = set()
    for line in takhrij.split('\n'):
        m = re.match(r'^و?(أخرجه|رواه)\s+(الإمام\s+)?(البخاري|مسلم)(?![\u0621-\u064a])\s*(?:- واللفظ له -\s*)?(.*)$',
                     line.strip())
        if m and not re.match(OTHER_BOOK, m.group(4)):
            books.add('bukhari' if m.group(3) == 'البخاري' else 'muslim')
            if re.match(r'^ومسلم|^والبخاري', m.group(4)):  # «أخرجه البخاري ومسلم ...»
                books |= {'bukhari', 'muslim'}
    return books


HADITH = r'^\[(\d+)( مكرر)?\]\s*(.*)$'  # a hadith's first line: «[311] عن أبي هريرة ...»


def virtues(text, sura, review):
    """The headings and their hadiths kept (and every hadith written to [review])."""
    lines = text.replace('\r', '').split('\n')
    groups, title, cur, part = [], None, None, None  # part: the bullet the lines go on ('takhrij', 'grade', ...)
    hadiths = []
    for i, line in enumerate(lines):
        s = line.strip()
        m = re.match(HADITH, s)
        if m:  # (a hadith given again under another heading: «[280 مكرر]»)
            cur = {'n': int(m.group(1)), 'again': bool(m.group(2)), 'text': m.group(3), 'takhrij': '', 'grade': None,
                   'title': title}
            hadiths.append(cur)
            part = 'text'
            continue
        # a heading: a short line on its own (after an empty one) just before a hadith; the hadiths after it are under it
        after = next((l.strip() for l in lines[i + 1:] if l.strip()), '')
        # (or ending with a colon, or the one under the section's own title)
        # (or a numbered one ending with a colon after an empty line, a few lines of the study between it and its hadith)
        # (or one of a list, «- ...», just before its hadith)
        short = s and not s.startswith(('•', '[')) and len(clean(s)) <= 120
        if short and (re.match(HADITH, after) and (i <= 1 or not lines[i - 1].strip() or clean(s).endswith(':')
                                                   or s.startswith('-')
                                                   or re.match(r'^(فضائل|فضل) سور', lines[i - 1].strip()))
                      or re.match(r'^\d+\s*-\s', s) and clean(s).endswith(':') and not lines[i - 1].strip()
                      or i == 1 and clean(s).rstrip(' -').endswith(':')):  # right under the section's title
            title, cur, part = s, None, None
            continue
        # another surah's section in this one's («فضائل سورة التكوير», the surahs studied together): its own title
        if short and re.match(r'^(فضائل|فضل) سور', s):
            title, cur, part = None, None, None
            continue
        # an empty line ends a hadith's grade (what follows is the study's next part)
        if not s and part == 'grade':
            part = None
            continue
        # a numbered paragraph of the study (the views of the schools of fiqh...): not under the heading before it
        if part != 'text' and re.match(r'^\d+\s*-\s', s) and len(s) > 120:
            title, cur, part = None, None, None
            continue
        if s.startswith('•'):
            b = re.sub(r'^\[\d+\]\s*', '', s.lstrip('• ').strip())  # «• [87] أخرجه البخاري ...»
            if cur is None:
                part = None
            elif b.startswith('الحكم على الأثر'):  # a companion's words, not the Prophet's: left out
                cur['athar'] = True
                part = 'other'
            elif b.startswith('الحكم على الحديث'):
                cur['grade'] = b.split(':', 1)[1].strip() if ':' in b else ''
                part = 'grade'
            elif cur['grade'] is None and re.match(r'^حديث (صحيح|حسن)|^حديث [^،.:]{1,50}? حديث (صحيح|حسن)', b):
                # a hadith studied before, its verdict first: «• حديث صحيح أخرجه مسلم ... وتقدم بيانه في رقم 280»
                cur['grade'] = b
                part = 'grade'
            elif b.startswith('أخرجه') or b.startswith('رواه'):
                cur['takhrij'] += b + '\n'
                part = 'takhrij'
            else:
                part = 'other'  # the narrators, the commentary: not shown
            continue
        if cur is not None and s:
            if part == 'text':
                cur['text'] += '\n' + s
            elif part == 'takhrij':
                cur['takhrij'] += s + '\n'
            elif part == 'grade':
                cur['grade'] += '\n' + s
    for h in hadiths:
        books = sahih(h['takhrij'])
        by = 'both' if books == {'bukhari', 'muslim'} else books.pop() if books else None
        g = h['grade']
        # شاهد/شواهد (supporting reports) hold the letters of واه: taken out before looking for a word of weakness
        bare = re.sub(r'\S*(شواهد|شاهد)\S*', '', g) if g else ''
        # (and واه only as a word of its own: not in رواه)
        weak = any(re.search(r'(?<![\u0621-\u064a])واه' if w == 'واه' else re.escape(w), bare) for w in WEAK)
        graded = g is not None and any(w in g for w in GOOD) and not weak
        # in al-Bukhari or Muslim, but this chain graded weak («متنه صحيح وإسناده ضعيف»): left out too
        keep = (by is not None and not weak) or graded
        # under no heading of virtues, or under the study's own «من الموقوفات», «من المراسيل»: not the Prophet's words
        if not h['text'].strip() or h.get('athar') or h['title'] is None or re.search(r'موقوف|مراسيل|مرسل|مقطوع', h['title']):
            keep = False
        if keep:
            why = 'KEPT: ' + ({'both': 'al-Bukhari and Muslim', 'bukhari': 'al-Bukhari', 'muslim': 'Muslim'}[by]
                              if by else 'graded sahih/hasan')
        elif h.get('athar'):
            why = "left: a companion's or follower's words (athar)"
        elif h['title'] is None:
            why = 'left: not under a heading of virtues'
        elif re.search(r'موقوف|مراسيل|مرسل|مقطوع', h['title']):
            why = "left: under the study's own heading of mawquf/mursal reports"
        elif g is None:
            why = 'left: no grade given, not in al-Bukhari or Muslim'
        elif re.search(r'مرسل|موقوف|مقطوع', bare):
            why = 'left: mursal, mawquf or maqtu (its grade says so)'
        elif weak:
            why = 'left: its grade names a weakness'
        else:
            why = 'left: its grade is not clearly sahih or hasan'
        one = lambda x: ' '.join(clean(x).split())  # noqa: E731 (one line each)
        review.write(f"{why}\t{sura}\t[{h['n']}{' مكرر' if h['again'] else ''}]\t{(h['title'] or '-')}\n"
                     f"\t\t{one(h['text'])}\n\t\tgrade: {one(g) if g else '-'}\n\n")
        if not keep:
            continue
        item = {'n': h['n'], 'text': clean(h['text']), **({'again': True} if h['again'] else {})}
        if by:
            item['by'] = by
        else:
            item['grade'] = clean(g)
        title = re.sub(r'^(\d+|[أبجد])?\s*-\s*', '', clean(h['title'])).rstrip(':').strip()  # the study's numbering: gaps here
        if groups and groups[-1]['title'] == title:
            groups[-1]['hadiths'].append(item)
        else:
            groups.append({'title': title, 'hadiths': [item]})
    return groups


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    db = sqlite3.connect(sys.argv[1])
    review = open(sys.argv[2] if len(sys.argv) > 2 else '/dev/null', 'w', encoding='utf-8')
    stats = {r[0]: r[1:] for r in db.execute('select surahNo, makkiMadani, revelationSeq from surah_stats')}
    surahs = {}
    kept = 0
    for sura, info, fadael, goal in db.execute(
            'select surahNo, surahNameInfo, surahFadael, surahGoals from surah_content order by surahNo'):
        kind, order = stats[sura]
        if kind not in ('مكية', 'مدنية') or not goal or not goal.strip():
            sys.exit(f'surah {sura}: {kind!r} {goal!r}')
        v = virtues(fadael or '', sura, review)
        kept += sum(len(g['hadiths']) for g in v)
        n = names(info, sura)
        surahs[str(sura)] = {**({'names': n} if n else {}), 'type': 'makki' if kind == 'مكية' else 'madani',
                             'order': order, 'goal': clean(goal), **({'virtues': v} if v else {})}
    if len(surahs) != 114:
        sys.exit(f'{len(surahs)} surahs')
    out = Path(__file__).resolve().parent.parent / 'assets' / 'learn' / 'surahs.json'
    out.write_text(json.dumps({'v': 1, 'source': 'Tafsir Center for Quranic Studies (https://tafsir.net), CC BY 4.0',
                               'surahs': surahs}, ensure_ascii=False, separators=(',', ':')), encoding='utf-8')
    print(f'{out}: {out.stat().st_size // 1024} KB, {kept} hadiths kept,',
          sum('virtues' in s for s in surahs.values()), 'surahs with virtues')


if __name__ == '__main__':
    main()
