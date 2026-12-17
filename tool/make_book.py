"""A light copy of a scanned book, for reading in the app (lib/data/books.dart). Archive.org's scans draw a page from two
colour pictures and a mask of the ink: slow on a phone (8 seconds a page on an old one). Only the mask is kept, its bytes
copied as they are: the same ink, black on white. Nothing is typed or redrawn.

al-Nujum al-Tawali' (1904): https://archive.org/details/ahmed_0410, the PDF of 27,675,267 bytes.

Run:  python3 tool/make_book.py <scan.pdf> nujum.pdf      (needs pikepdf), then upload it to Talqin's files, books/v1/
"""
import sys

import pikepdf
from pikepdf import Dictionary, Name, Stream

src = pikepdf.open(sys.argv[1])
out = pikepdf.new()
for i, page in enumerate(src.pages):
    masks = [x.SMask for x in page.Resources.XObject.values() if "/SMask" in x]
    assert len(masks) == 1, i
    m = masks[0]
    assert m.Filter == Name.JBIG2Decode and [int(v) for v in m.Decode] == [1, 0] and "/DecodeParms" not in m, i
    ink = Stream(out, m.read_raw_bytes())  # without the mask's Decode, the ink is black on white
    ink.Type, ink.Subtype, ink.ColorSpace, ink.Filter = Name.XObject, Name.Image, Name.DeviceGray, Name.JBIG2Decode
    ink.Width, ink.Height, ink.BitsPerComponent = m.Width, m.Height, 1
    _, _, w, h = [float(v) for v in page.MediaBox]
    out.add_blank_page(page_size=(w, h))
    out.pages[-1].Resources = Dictionary(XObject=Dictionary(I=out.make_indirect(ink)))
    out.pages[-1].Contents = Stream(out, b"q %g 0 0 %g 0 0 cm /I Do Q" % (w, h))
out.save(sys.argv[2], object_stream_mode=pikepdf.ObjectStreamMode.generate, deterministic_id=True)
print(len(out.pages), "pages")
