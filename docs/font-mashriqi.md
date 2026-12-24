# The Mashriqi Warsh font (removed)

The app no longer has this font. Since December 2026 the Warsh text in the Mashriqi dabt is the Shathili Mushaf's
own pages and lines, cut from them (never a font); the text Mushaf is drawn in the Complex's own font, unchanged, in the
Maghribi dabt. Readers who read the text in this font were moved to the Shathili Mushaf, their plans with them. This
page stays as the record of why.

`assets/fonts/uthmanic_warsh.ttf` ("KFGQPC Warsh Uthmanic ScriptEst", version 2.00, 2023) was the King Fahd Glorious
Quran Printing Complex's Warsh font, version 2.1, changed by Duhaim al-Buraidi to the Mashriqi (Eastern) dabt, the
eastern way of writing the dots and vowels. The font says so itself (its description, dated 1/10/1444 AH). The app
used it as the default Warsh script; the Complex's own font, unchanged, is `assets/fonts/uthmanic_warsh_maghribi.ttf`.

The font only draws the text: the Quran's text the app keeps, searches and follows is the Complex's Warsh text,
version 2.1, unchanged, whichever font is chosen. A mistake in the font is a mistake in what the reader sees.

## Its licence

The Complex's licence, written in both fonts, says the font "may not be reproduced, modified without the express
written approval of King Fahd Glorious Quran Printing Complex". We know of no such approval for this copy. We did not
change it; we found no other Warsh font in the Mashriqi dabt.

## What changed

| | The Complex's font (Maghribi) | The Mashriqi copy |
|---|---|---|
| fa | one dot below | one dot above |
| qaf | one dot above | two dots above |
| noon at a word's end | no dot | its dot |
| damma, dammatan, fatha with two dots | Maghribi shape | Eastern shape |

Drawn differently: 13 of the font's 559 characters, and 51 of its joined forms and ligatures, the shapes that have no
character of their own and that the font picks while it joins the letters (fa and qaf before alef maksura among them).
A reader on the Itqan community pointed out these joined forms; the first comparison had looked at the characters
only. Four forms of fa changed width (one initial form from 1229 to 1313 units). Many marks sit in other places, as
the new dots ask (fatha raised over fa and qaf, kasra raised under fa, the new damma shifted).

<img src="images/font-mashriqi.png" alt="The same ayahs in the Complex's font and in the Mashriqi copy" width="700">

## Two drawing mistakes

On 2026-12-24 every word of the Quran (77,860 words, 22,627 different ones) was drawn in both fonts with HarfBuzz,
the text engine Flutter uses, and compared: which shapes each word uses, where each mark sits, whether a mark now
touches another mark or a letter, and whether a joined shape leaves a mark out. Each of the 81 changed shapes the
text uses, and the words whose marks moved most, were then looked at. Two mistakes were found:

- 68:1, its first word (noon, shadda, damma, madda, the small high waqf sign): the shadda is not drawn.
- 55:38, 55:55 and 55:73, the same word: the tanween is drawn over the small high waqf sign.

<img src="images/font-mashriqi-defects.png" alt="The two words in the Complex's font and in the Mashriqi copy" width="700">

Turning off the font's own options for these words (`calt`, `mkmk`) moves one clash to another place, so the app
cannot fix them without changing the font.

There may be more: this check was made by a program and by an AI, Claude, looking at the pictures; it was not made on
a phone, and no Warsh specialist has reviewed it. A mark placed a little wrong without touching anything would not be
caught.

## Every changed shape, for a reviewer

The 81 changed shapes the Quran's text uses, each in its first word (sura:ayah, and how many words use it), in the
Complex's font, in the Mashriqi copy, and both on top of each other (red: only in the Complex's font; blue: only in
the Mashriqi copy):

<img src="images/font-mashriqi-shapes-1.png" alt="Changed shapes 1 to 41" width="900">

<img src="images/font-mashriqi-shapes-2.png" alt="Changed shapes 42 to 81" width="900">

The rarest of them, larger, with the two words that pick another shape of tha (2:217 and 49:12):

<img src="images/font-mashriqi-rare-1.png" alt="The rarest changed shapes, larger" width="500">

<img src="images/font-mashriqi-rare-2.png" alt="The rarest changed shapes, larger (2)" width="500">
