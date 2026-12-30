"""Build a second contact sheet from ./islands.sh gallery captures."""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

root = Path("benchmarks")
sheet = Image.new("RGB", (1760, 1960), "#102f32")
pen = ImageDraw.Draw(sheet)
font = ImageFont.truetype("DejaVuSans.ttf", 22)
rows = [s for s in (root/"islands-gallery.log").read_text().splitlines() if s.startswith("GALLERY ")]
assert len(rows) == 6
for row, line in enumerate(rows):
    seed, area, width, length = map(int, line.split()[1:])
    top = 16 + row*324
    pen.text((22, top), f"Seed {seed}    ·    {area/1e6:.3f} km²    ·    {width} × {length} m",
             "#ffda97", font)
    left = 22
    for shot in ["map.png", "shore.jpg", "bay.jpg", "cliff.jpg"]:
        frame = Image.open(root/f"isle-{seed}-{shot}")
        frame.thumbnail((480, 270), Image.Resampling.LANCZOS)
        sheet.paste(frame, (left, top + 34))
        left += frame.width + 12
sheet.save("docs/islands/landings.jpg", quality=92)
