"""Lay out actual captures from ./islands.sh rocks, omitting the HUD strip."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

source = Path("benchmarks")
destination = Path("docs/geology")
font = ImageFont.truetype("DejaVuSans.ttf", 21)
shots = [
    ("whole","Island"), ("massif","Mountain"), ("summit","Summit view"),
    ("Ridge","Ridge"), ("Valley","Valley"), ("Country","Countryside"),
    ("Meadow","Lowland"), ("Rock","Outcrop"), ("face","Bluff"),
    ("bay","Bay"), ("walk","Walking"), ("cut","Excavation")]
scenes = [line.split()[1:3] for line in (source/"islands-rocks.log").read_text().splitlines()
          if line.startswith("SCENE ")]
assert len(scenes)==8
for seed, elevation in scenes:
    sheet = Image.new("RGB",(1820,1520),"#102f32")
    pen = ImageDraw.Draw(sheet)
    for i,(suffix, caption) in enumerate(shots):
        x,y=12+i%3*603,10+i//3*380
        frame = Image.open(source/f"isle-{seed}-{suffix}.jpg")
        assert frame.size==(1600,900)
        frame = frame.crop((0,76,1600,900)).resize((590,304), Image.Resampling.LANCZOS)
        sheet.paste(frame,(x,y))
        pen.text((x+4,y+318),f"{caption}     ·     {seed}     ·     Summit {float(elevation):.0f} m","#ffda97",font)
    sheet.save(destination/f"scene-{seed}.jpg",quality=94)
