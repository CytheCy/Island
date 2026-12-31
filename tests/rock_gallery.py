"""Arrange complete 1600 × 900 game frames from the isolated art runner."""
from pathlib import Path
from PIL import Image, ImageDraw
from ground_gallery import font

ROOT = Path("benchmarks/rocks")
OUT = Path("docs/rocks")
OUT.mkdir(exist_ok=True)


def sheet(name, title, rows):
    board = Image.new("RGB", (3264, 100 + len(rows) * 968), "#102d31")
    draw = ImageDraw.Draw(board)
    draw.text((24, 22), "ISLAND     /     04C      •      " + title,
              font=font(40, True), fill="#ffdb9f")
    for i, row in enumerate(rows):
        for j, (source, caption) in enumerate(row):
            x, y = 24 + j * 1616, 94 + i * 968
            with Image.open(source) as image:
                assert image.size == (1600, 900)
                board.paste(image, (x, y))
            draw.text((x, y + 912), caption, font=font(28), fill="#e2f1e7")
    board.save(OUT / (name + ".jpg"), quality=94, subsampling=0)


if __name__ == "__main__":
    baseline = Path("benchmarks/c-baseline")
    if not (baseline / "full-158-Summit-1.png").exists():
        baseline = Path("benchmarks/details")
    sets = {"headland": ["845305-Cliff", "845305-Rock", "845305-RockEdge", "845305-Ridge"],
            "shore": ["845310-Cliff", "845306-Beach", "845571-PondEdge"],
            "upland": ["158-Summit", "845643-Summit", "158-Excavation"]}
    for group, sites in sets.items():
        sheet("control-" + group, "Salish v4    /    Ground details", [
            [(baseline / f"full-{site}-{j}.png", f"{site}    •    {tag}")
             for j, tag in enumerate(["Off", "Medium"])] for site in sites])
        if all((ROOT / f"full-{s}-1.png").exists() for s in sites):
            sheet(group, "Stage 4B.1    /    Stage 4C", [
                [(path / f"full-{s}-1.png", f"{s}    •    {label}")
                 for path, label in [(baseline, "v4"), (ROOT, "v5")]] for s in sites])
    if (ROOT / "Rock-1-coarse.png").exists():
        sheet("diagnosis", "845305 Rock    /    v4", [
            [(ROOT / f"Rock-{j}-{mode}.png", f"{mode}    •    {label}")
             for j, label in enumerate(["Hybrid", "Full mesh"])]
            for mode in ["default", "smooth", "ambient", "coarse"]])

    if (ROOT / "control-steep.png").exists() and (ROOT / "full-845306-Cliff-1.png").exists():
        sheet("bluff", "Steep shore    /    845306", [
            [(ROOT / "control-steep.png", "v4    •    original stone finish"),
             (ROOT / "full-845306-Cliff-1.png", "v5    •    Salish")]])
    if (ROOT / "field-845643-Summit-1.png").exists():
        sites = ["845305-Cliff", "845310-Cliff", "845306-Cliff", "845643-Summit"]
        sheet("exposures", "Coastal and upland blocks    /    v5", [
            [(ROOT / f"field-{site}-{j}.png", f"{site}    •    {tag}")
             for j, tag in enumerate(["Detail", "Surroundings"])] for site in sites])
    if (ROOT / "roof-3.png").exists():
        sites = [("Meadow", "Grassy hillside    •    8.34 m erratic"),
                 ("Scree", "Rockfall deposit    •    2.22 m talus"),
                 ("Tide", "Waterline    •    1.51 m keel"),
                 ("Erratic", "Beach    •    8.40 m erratic")]
        sheet("deposits", "Natural placements    /    158", [
            [(ROOT / f"{site}-{j}.png", f"{tag}    /    {height}")
             for j, height in enumerate(["Eye height", "Elevated"])] for site, tag in sites])
        directions = ["Seaward", "Along the beach", "Wall", "Undercut"]
        sheet("overhang", "Beneath the bluff    /    158", [
            [(ROOT / f"roof-{j}.png", directions[j]) for j in pair] for pair in [(0, 1), (2, 3)]])
    if (ROOT / "specimen.png").exists():
        families = ["Glacial oval", "Flat slab", "Joint block", "Keel", "Split stone",
                    "Beds", "Surf worn", "Embedded", "Quartz breccia", "Erratic", "Talus"]
        panels = [(ROOT / f"family-{j:02d}.png", f"{j+1:02d}    /    {label}")
                  for j, label in enumerate(families)]
        panels.append((ROOT / "specimen.png", "Talus    /    Variant 2"))
        for k in range(2):
            sheet(f"library-{k+1}", "Rock gallery    /    Ten variants per family",
                  [panels[j:j+2] for j in range(k*6, k*6+6, 2)])
    if (ROOT / "tunnel.png").exists() and (ROOT / "dense.png").exists():
        sheet("verification", "Verification fixtures    /    845305", [
            [(ROOT / "tunnel.png", "Five overlapping cuts into the flank"),
             (ROOT / "dense.png", "High    /    synthetic collision and rendering load")]])
    if (ROOT / "tuning-LOD.png").exists():
        effects = [("Geological-shading", "Stone finish disabled"), ("Default", "Salish defaults"),
                   ("Minerals", "Minerals ×2"), ("Moss-and-lichen", "Moss and lichen ×2"),
                   ("Collision", "Hull edges and support samples"), ("LOD", "Mesh level")]
        views = [(ROOT / f"tuning-{mode}.png", caption) for mode, caption in effects]
        sheet("inspection", "Live F8 controls    /    845305",
              [views[j:j+2] for j in range(0, 6, 2)])
