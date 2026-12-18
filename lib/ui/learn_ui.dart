// What the adhkar's and the learn part's pages share (screens/adhkar_screen.dart, words_screen.dart...): the page while
// its file is read, the surah and the ayah chosen, ayahs in the Mushaf's script with words that can be tapped, verses of
// a poem, and the sources at the end.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:go_router/go_router.dart';

import '../app.dart' show quranAddress;
import '../data/books.dart';
import '../data/library.dart';
import '../l10n/app_localizations.dart';
import '../recite/listen.dart' show ReciterPlayer;
import '../services.dart';
import 'screens/mutashabihat_screen.dart' show ayahsOf;
import 'links.dart';
import 'theme.dart';
import 'widgets/common.dart';

/// A page that shows [data] once it is read (and the page has slid in).
class LearnPage<T> extends StatefulWidget {
  final String Function(T? data) title;
  final Future<T> Function(BuildContext context) data;
  final Widget Function(BuildContext context, T data) body;
  final List<Widget> actions;
  const LearnPage({super.key, required this.title, required this.data, required this.body, this.actions = const []});

  @override
  State<LearnPage<T>> createState() => _LearnPageState<T>();
}

class _LearnPageState<T> extends State<LearnPage<T>> {
  T? _data;

  @override
  void initState() {
    super.initState();
    widget.data(context).then((d) async {
      if (mounted) await slidIn(context);
      if (mounted) setState(() => _data = d);
    });
  }

  @override
  Widget build(BuildContext context) {
    final d = _data;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        // a long title (a poem's): smaller, not cut
        appBar: AppBar(
            title: FittedBox(fit: BoxFit.scaleDown, child: Text(widget.title(d))),
            actions: [...widget.actions, const HomeButton()]),
        body: d == null ? const Center(child: LoadingDot(size: 12)) : widget.body(context, d),
      ),
    );
  }
}

/// The room around a learn page's list.
EdgeInsets learnPadding(BuildContext context) => EdgeInsets.fromLTRB(16, 4, 16, 28 + MediaQuery.paddingOf(context).bottom);

/// The Mushaf read, as it counts its ayahs.
QuranIndex indexOf(BuildContext context) => context.talqin.mushafs.reading ?? context.talqin.library.index!;

bool inEnglish(BuildContext context) => Localizations.localeOf(context).languageCode != 'ar';

/// Arabic text, right to left in every language of the app.
class ArabicText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final TextAlign? align;
  final int? maxLines;
  const ArabicText(this.text, {super.key, required this.style, this.align, this.maxLines});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: Text(text,
            textDirection: TextDirection.rtl,
            textAlign: align ?? TextAlign.start,
            maxLines: maxLines,
            overflow: maxLines == null ? null : TextOverflow.ellipsis,
            style: style),
      );
}

/// A page's first lines: what it is (and, in English, that its texts are in Arabic).
class LearnIntro extends StatelessWidget {
  final String text;
  final bool arabicOnly;
  const LearnIntro(this.text, {super.key, this.arabicOnly = true});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
            [text, if (arabicOnly && inEnglish(context)) AppLocalizations.of(context).learnArabic]
                .where((x) => x.isNotEmpty)
                .join(' '),
            style: TextStyle(fontSize: 13.5, color: context.colors.soft, height: 1.6)),
      );
}

/// Where the texts come from, small at the end.
class LearnCredit extends StatelessWidget {
  final String text;
  const LearnCredit(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Text(text, style: TextStyle(fontSize: 12, color: context.colors.faint, height: 1.6)),
      );
}

/// One chosen among [items] ([label]: how each is shown).
class ChooseField<T> extends StatelessWidget {
  final String name;
  final IconData? icon;
  final List<T> items;
  final T value;
  final String Function(T item) label;
  final ValueChanged<T> onChanged;
  const ChooseField(
      {super.key,
      required this.name,
      this.icon,
      required this.items,
      required this.value,
      required this.label,
      required this.onChanged});

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<T>(
        key: ValueKey((name, value, items.length)),
        initialValue: value,
        isExpanded: true,
        menuMaxHeight: 420,
        decoration: InputDecoration(
            labelText: name, prefixIcon: icon == null ? null : Icon(icon, color: context.colors.primary)),
        items: [
          for (final x in items) DropdownMenuItem(value: x, child: Text(label(x), overflow: TextOverflow.ellipsis)),
        ],
        // closed, only the chosen one laid out (else all of them, to size the field: slow the first time)
        selectedItemBuilder: (_) => [
          for (final x in items) x == value ? Text(label(x), overflow: TextOverflow.ellipsis) : const SizedBox.shrink(),
        ],
        onChanged: (v) => v == null ? null : onChanged(v),
      );
}

/// Where [words] are (their surah if [surah], their ayahs, their page): a tap opens them on the Quran page.
class AyahsHead extends StatelessWidget {
  final QuranIndex index;
  final List<int> words;
  final bool surah;
  const AyahsHead({super.key, required this.index, required this.words, this.surah = true});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = context.colors;
    final ayahs = ayahsOf(t, index, words.first, words.last);
    return Tooltip(
      message: t.learnOpenAyah,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => context.go(quranAddress(word: words.first, mark: true, to: words.last)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            Expanded(
              child: Text(surah ? '${t.surahName(context.surahName(index.q.sura[words.first]))} · $ayahs' : ayahs,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.primaryText)),
            ),
            Text(t.pageN(index.pageOf(words.first)), style: TextStyle(fontSize: 12, color: c.soft)),
            const SizedBox(width: 6),
            Icon(Icons.menu_book_rounded, size: 16, color: c.primary),
          ]),
        ),
      ),
    );
  }
}

/// The words of ayahs [from]..[to] of a surah (the text's count).
List<int> ayahWords(QuranIndex index, int sura, int from, int to) =>
    [for (var a = from; a <= to; a++) ...ReciterPlayer.wordsOf(index.text, sura, a)];

/// Words of the Quran in the Mushaf's script, each ayah's number after its last word; a word tapped ([onWord]), the
/// one [chosen] coloured.
class QuranWords extends StatefulWidget {
  final QuranIndex index;
  final List<int> words;
  final void Function(int word)? onWord;
  final int? chosen;
  final double size;
  final TextAlign align;
  final bool numbers;
  const QuranWords(
      {super.key,
      required this.index,
      required this.words,
      this.onWord,
      this.chosen,
      this.size = 22,
      this.align = TextAlign.start,
      this.numbers = true});

  @override
  State<QuranWords> createState() => _QuranWordsState();
}

class _QuranWordsState extends State<QuranWords> {
  final _text = GlobalKey();

  void _tapped(TapUpDetails d) {
    final p = _text.currentContext?.findRenderObject();
    if (p is! RenderParagraph) return;
    final at = p.getPositionForOffset(p.globalToLocal(d.globalPosition)).offset;
    var end = 0;
    for (final w in widget.words) {
      end += _shown(w).length;
      if (at < end) return widget.onWord!(w);
    }
  }

  /// A word as shown: its ayah's number after the last one, a space.
  String _shown(int w) => '${widget.index.q.text[w]}${_end(w)} ';

  String _end(int w) {
    final q = widget.index.q;
    final s = q.sura[w], a = q.ayah[w];
    if (!widget.numbers || a == 0 || (w + 1 < q.length && q.sura[w + 1] == s && q.ayah[w + 1] == a)) return '';
    final mark = q.markers['$s:$a'];
    return mark == null ? '' : ' $mark';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final q = widget.index.q;
    final text = SizedBox(
      width: double.infinity,
      child: Text.rich(
        key: _text,
        TextSpan(children: [
          for (final w in widget.words) ...[
            TextSpan(
              text: q.text[w],
              style: w == widget.chosen ? TextStyle(color: c.primaryText, backgroundColor: c.markerSoft) : null,
            ),
            TextSpan(text: '${_end(w)} ', style: TextStyle(color: c.ayahMark)),
          ],
        ]),
        textDirection: TextDirection.rtl,
        textAlign: widget.align,
        style: TextStyle(fontFamily: quranFont, fontSize: widget.size, height: 1.95, color: c.quranText),
      ),
    );
    return widget.onWord == null
        ? text
        : MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(behavior: HitTestBehavior.opaque, onTapUp: _tapped, child: text),
          );
  }
}

/// A verse of a poem: its two halves side by side where there is room, else one under the other; its number ([number])
/// first; the second half as a line to fill while [hidden].
class VerseLines extends StatelessWidget {
  final (String, String) verse;
  final int? number;
  final bool hidden;
  final double size;
  const VerseLines(this.verse, {super.key, this.number, this.hidden = false, this.size = 17});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final style = TextStyle(fontSize: size, height: 1.9, color: c.text);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: LayoutBuilder(builder: (context, box) {
        final wide = box.maxWidth >= 560;
        final first = Text(verse.$1, style: style);
        final Widget second = hidden
            ? Semantics(
                label: '…',
                child: Text('…  …  …  …', style: style.copyWith(color: c.faint)),
              )
            : Text(verse.$2, style: style);
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (number != null)
            SizedBox(
              width: 34,
              child: Padding(
                padding: EdgeInsets.only(top: size * 0.42),
                child: Text('$number', style: TextStyle(fontSize: 12, height: 1.4, fontWeight: FontWeight.w700, color: c.primary)),
              ),
            ),
          Expanded(
            child: wide
                ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(child: first),
                    const SizedBox(width: 20),
                    Expanded(child: second),
                  ])
                : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    first,
                    Padding(padding: const EdgeInsetsDirectional.only(start: 28), child: second),
                  ]),
          ),
        ]);
      }),
    );
  }
}

/// A published book, read inside the app; where it cannot be (a build without Talqin's files), its own page is opened.
class BookCard extends StatelessWidget {
  final Book book;
  const BookCard(this.book, {super.key});

  @override
  Widget build(BuildContext context) {
    final inside = book.inApp, page = book.page;
    if (!inside && page == null) return const SizedBox();
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SoftCard(
        onTap: () => inside ? context.push('/book/${book.id}') : openLink(context, page!),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              ArabicText(book.title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.text, height: 1.5)),
              ArabicText(book.by, style: TextStyle(fontSize: 13, color: c.soft, height: 1.6)),
            ]),
          ),
          const SizedBox(width: 12),
          Icon(inside ? Icons.auto_stories_outlined : Icons.open_in_new_rounded, size: 20, color: c.primary),
        ]),
      ),
    );
  }
}

/// Under a text cut short: an arrow down and [label] ("read more" when not said), or an arrow up and [less] ("hide").
class MoreButton extends StatelessWidget {
  final bool open;
  final String? label, less;
  final VoidCallback onTap;
  const MoreButton({super.key, required this.open, required this.onTap, this.label, this.less});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        onPressed: onTap,
        style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4), visualDensity: VisualDensity.compact),
        icon: Icon(open ? Icons.expand_less_rounded : Icons.expand_more_rounded, size: 20),
        label: Text(open ? less ?? t.learnLess : label ?? t.learnMore),
      ),
    );
  }
}

/// The next one of a list read in order, at a page's end.
class NextButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const NextButton(this.label, {super.key, required this.onTap});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16),
        child: FilledButton.tonal(
          onPressed: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Flexible(child: Text(label, textAlign: TextAlign.center)),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward_rounded, size: 18),
            ]),
          ),
        ),
      );
}
