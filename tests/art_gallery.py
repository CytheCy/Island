"""Arrange untouched game renders into the Stage 4A comparison plates."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path("benchmarks/art")
OUT = Path("docs/art")
STYLES = ["Original Stage 3D", "Natural Pacific Northwest", "Cozy Storybook",
          "Detailed Voxel", "Painterly Hybrid"]
GROUPS = {
    "Close-up": ["Close", "Shore"],
    "Coast": ["Rock", "Harbor", "Shore", "Beach"],
    "Inland": ["Meadow", "Dry", "Valley", "Wetland"],
    "Mountains": ["Cliff", "Rock", "Ridge", "Summit"],
    "Freshwater": ["Pond", "Creek", "Wetland"],
    "Excavation": ["Excavation"],
    "Distance": ["Overview", "Ridge", "Harbor", "Summit"]
}


def font(size, bold=False):
    return ImageFont.truetype("DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf", size)


def sheet(title, lighting, rows):
    width, height, margin, gap = 544, 306, 32, 12
    canvas = Image.new("RGB", (2*margin+5*width+4*gap, 114+len(rows)*(height+50)), "#102d31")
    draw = ImageDraw.Draw(canvas)
    draw.text((margin, 18), "ISLAND    /    04A     •     "+title, fill="#ffce8c", font=font(26, True))
    for i, style in enumerate(STYLES):
        x = margin+i*(width+gap)
        draw.text((x, 65), f"{i}    {style}", font=font(22, True), fill="#ebf4f0")
        for j, (seed, label) in enumerate(rows):
            y = 108+j*(height+50)
            path = ROOT/f"{lighting}-{seed}-{label}-{i}.png"
            with Image.open(path) as image:
                assert image.size == ((2880,1800) if lighting=="native" else (1600,900))
                image.thumbnail((width,height), Image.Resampling.LANCZOS)
                canvas.paste(image, (x+(width-image.width)//2,y))
            draw.text((x+2,y+height+7), f"{seed}    /    {label}    ·    {style}",
                      font=font(17), fill="#e4d5b5")
    canvas.save(OUT/(title.lower().replace(" ","-")+".jpg"), quality=94, subsampling=0)


def plates():
    OUT.mkdir(exist_ok=True)
    rows = []
    for path in sorted(ROOT.glob("full-*-*-0.png")):
        _, seed, label, _ = path.stem.split("-")
        rows.append((seed, label))
    assert len(set(k for k,_ in rows)) >= 8
    for name, labels in GROUPS.items():
        sheet(name, "full", [row for row in rows if row[1] in labels])
    for mode, name in [("full","Complete"),("material","Materials only")]:
        for j in range(0,len(rows),6):
            sheet(f"{name} {1+j//6}",mode,rows[j:j+6])
    sheet("Native", "native", [("158","Shore"),("158","Close"),("845305","Cliff")])


if __name__ == "__main__":
    plates()
