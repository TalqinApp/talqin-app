// The 60 hizbs of the Warsh Mushaf (two to a juz), as the Maghreb's Mushafs divide them.
//
// Sources, agreeing on all 60: Nur al-Hifz's data (github.com/smartmaker-devs/nuralhifz-data, CC BY 4.0, credited
// in assets/licenses/hizbs.txt), read from the Moroccan Muhammadi Mushaf's pages; and
// radouane-saddiki/Quran (MIT), from the King Fahd Warsh text's ۞ signs. Checked against the app's own text by
// tool/check_hizbs.py: every start is a whole ayah starting at a ۞ sign or a surah, the odd ones are the text's juz
// starts, and each is a Kufan ayah's start too (the Warsh 6236 Mushaf's count), so one table serves every Mushaf.
// (quran-meta's Warsh quarters are Hafs's, put on Warsh numbers: not used.)

/// Each hizb's first ayah, as the riwayah's text (Warsh, Madani count) numbers it; a surah's first ayah: from its
/// basmala.
const hizbStarts = <(int, int)>[
  (1, 1), (2, 75), (2, 141), (2, 201), (2, 251), (3, 15), (3, 91), (3, 171), (4, 24), (4, 86),
  (4, 147), (5, 25), (5, 84), (6, 37), (6, 112), (7, 4), (7, 87), (7, 171), (8, 41), (9, 34),
  (9, 94), (10, 26), (11, 6), (11, 83), (12, 53), (13, 21), (15, 1), (16, 51), (17, 1), (17, 99),
  (18, 74), (20, 1), (21, 1), (22, 1), (23, 1), (24, 21), (25, 21), (26, 111), (27, 58), (28, 51),
  (29, 46), (31, 21), (33, 31), (34, 24), (36, 27), (37, 145), (39, 31), (40, 41), (41, 46), (43, 23),
  (46, 1), (48, 18), (51, 31), (55, 1), (58, 1), (62, 1), (67, 1), (72, 1), (78, 1), (87, 1),
];
