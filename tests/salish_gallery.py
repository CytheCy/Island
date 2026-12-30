"""Stage 4A.1. Label actual game frames and check the angular horizon in the PNGs."""
from math import atan2, cos, degrees, hypot, radians, sin, tan
from pathlib import Path
from statistics import mean, median
from PIL import Image, ImageChops, ImageDraw, ImageFont, ImageStat

ROOT = Path("benchmarks/salish")
OUT = Path("docs/salish")
SEEDS = [158, 845305, 845530]
SITES = ["Beach", "Bluff", "Summit"]
LIGHT = ["Original Stage 3D", "Natural Pacific Northwest", "Painterly Hybrid", "Salish"]
GROUPS = {
    "Pasture": ["Meadow", "Dry", "Wetland", "Valley"],
    "Shore": ["Harbor", "Shore", "Beach"],
    "Highlands": ["Summit", "Ridge", "Rock", "Cliff"],
    "Water": ["Pond", "Creek"],
    "Underfoot": ["Close", "Excavation"],
    "Overview": ["Overview"],
}


def frame(name):
    with Image.open(ROOT / (name + ".png")) as source:
        assert source.size == (1600, 900), name
        return source.convert("RGB")


def font(size, bold=False):
    return ImageFont.truetype("DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf", size)


def plate(filename, title, columns, rows, width=608, crop=None):
    height = round(width * (crop[3] - crop[1]) / (crop[2] - crop[0])) if crop else width*9//16
    out = Image.new("RGB", (44 + len(columns)*(width+12), 104+len(rows)*(height+46)), "#102e35")
    ink = ImageDraw.Draw(out)
    ink.text((28, 16), "ISLAND   /   04A.1      "+title, font=font(27, True), fill="#ffda99")
    for i, heading in enumerate(columns):
        x = 28 + i*(width+12)
        ink.text((x, 62), heading, font=font(21, True), fill="#c8e5dd")
        for j, (label, files) in enumerate(rows):
            y = 100 + j*(height+46)
            image = frame(files[i])
            if crop:
                image = image.crop(crop)
            out.paste(image.resize((width, height), Image.Resampling.LANCZOS), (x,y))
            ink.text((x+1, y+height+6), label+"   /   "+heading, fill="#ebdfc6", font=font(17))
    out.save(OUT / (filename+".jpg"), quality=95, subsampling=0)


def comparison():
    rows = sorted(tuple(p.stem.split("-")[1:3]) for p in ROOT.glob("full-*-*-5.png"))
    assert len(rows) == 28 and len({r[0] for r in rows}) == 8
    for mode, lighting in [("full", "Complete"), ("material", "Common daylight")]:
        for group, labels in GROUPS.items():
            items = [(f"{seed}   ·   {site}", [f"{mode}-{seed}-{site}-{i}" for i in [0,1,4,5]])
                     for seed, site in rows if site in labels]
            plate(mode+"-"+group.lower(), group+"    /    "+lighting, LIGHT, items)
    items = [(f"{seed}   ·   {site}", [f"full-{seed}-{site}-{i}" for i in [2,3,5]])
             for seed, site in rows if site in ("Rock", "Excavation", "Shore", "Dry")]
    plate("accents", "Light and close detail", ["Cozy Storybook", "Detailed Voxel", "Salish"], items, 768)


def horizon():
    directions = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
    for seed in SEEDS:
        rows = [(d+f"   ·   {i*45}°", [f"{seed}-{site}-{i*45}" for site in SITES])
                for i, d in enumerate(directions)]
        plate(str(seed), f"{seed}    /    Compass sweep", SITES, rows, 704)
    for site in SITES:
        rows = [(str(seed), [f"{seed}-{site}-east-{v}" for v in ["0.0", "0.25", "0.8", "1.0"]])
                for seed in SEEDS]
        plate(site.lower(), site+"    /    East", ["Disabled", "Very faint", "Salish", "Stronger"], rows)
    rows = [(str(seed), [f"{seed}-Beach-{v}" for v in ["fov-55", "90", "fov-100"]]) for seed in SEEDS]
    plate("fov", "Vertical field of view", ["55°", "72°", "100°"], rows, 736)
    rows = [(site, [f"158-{site}-off", f"158-{site}-90"]) for site in ["Valley","Meadow","Ridge"]]
    plate("inland", "158    /    Facing east", ["Disabled", "Salish"], rows, 880)
    rows = [(str(seed), [f"{seed}-Beach-east-0.8"]) for seed in SEEDS]
    plate("skyline", "East    /    Native pixels", ["Beach   ·   72° vertical FOV"], rows, 1600, (0, 260, 1600, 530))
    rows = [(f"{i}/90", [f"158-Beach-walk-{i}"]) for i in range(15, 91, 15)]
    plate("turn", "158    /    Moving and turning", ["East toward southeast"], rows, 1440, (0, 265, 1600, 550))


def west():
    rows = [(str(seed), [f"{seed}-West-{v}" for v in ("off", "default", "rotated")]) for seed in SEEDS]
    plate("west", "Looking west    /    Bearing check", ["Disabled","Salish 90°","Diagnostic 270°"], rows, 736)
    plate("bay", "158    /    Crossing the bay", ["Disabled", "Salish"],
          [("Shore",["158-Bay-off","158-Bay-default"])], 1024)
    delta = ImageChops.difference(frame("158-Bay-off"),frame("158-Bay-default")).convert("L")
    assert delta.crop((1100,340,1530,412)).getextrema()[1] <= 1
    assert delta.crop((80,391,419,418)).getextrema()[1] >= 10
    for seed, files in rows:
        off, normal, rotated = [frame(v).crop((0,335,1600,399)).convert("L") for v in files]
        kept = ImageStat.Stat(ImageChops.difference(off,normal)).mean[0]
        moved = ImageStat.Stat(ImageChops.difference(off,rotated)).mean[0]
        print(seed, "west ocean Y8 error and rotated delta", kept, moved)
        assert kept < .02 and moved > .1


def measure(seed):
    off = frame(f"{seed}-Beach-east-0.0").convert("L")
    on = frame(f"{seed}-Beach-east-0.8").convert("L")
    focal = 450/tan(radians(36))
    changes, offsets, peaks = [], [], []
    for x in range(1600):
        top = 0
        for y in range(335, 400):
            diff = off.getpixel((x, y)) - on.getpixel((x, y))
            if diff < 3:
                continue
            changes.append(diff)
            forward = focal*cos(.08)+(449.5-y)*sin(.08)
            up = (449.5-y)*cos(.08)-focal*sin(.08)
            top = max(top, degrees(atan2(up, hypot(x-799.5,forward))))
            offsets.append(degrees(atan2(x-799.5,forward)))
        if top:
            peaks.append(top)
    assert min(offsets) >= -48 and max(offsets) <= 48 and max(peaks) <= 3
    west = [frame(f"{seed}-Beach-{v}").crop((0,320,1600,399)) for v in ("270","west-off")]
    # Equivalent yaw (+90 vs -270) can differ by subpixel rounding.
    west_error = max(ImageStat.Stat(ImageChops.difference(*west)).mean)
    print(seed, "west mean channel error", round(west_error, 5))
    assert west_error < .02
    print(seed, "min/max offset, median/max height, mean/max delta Y8",
          [round(x,2) for x in (min(offsets),max(offsets),median(peaks),max(peaks),mean(changes),max(changes))])


def occlusion():
    # This hill interrupts the eastern sky in the Valley exposure. The same
    # angular patch is clear in the Ridge exposure with the same world key.
    hill = (620, 374, 712, 397)
    for site in ["Valley", "Ridge", "Meadow"]:
        off, normal = [frame(f"158-{site}-{v}") for v in ("off","90")]
        delta = ImageChops.difference(off,normal).convert("L")
        peak = delta.crop(hill).getextrema()[1]
        print(site, "peak change inside angular test patch", peak)
        assert peak >= 10 if site == "Ridge" else peak <= 1
        if site == "Valley":
            assert delta.crop((400,374,540,397)).getextrema()[1] >= 10


def motion():
    # Project a grid of fixed world directions into each camera. The ridge
    # should retain its luminance at those directions despite yaw and motion.
    def samples(name, turn, fov=72):
        image = frame("158-Beach-"+name).convert("L")
        focal = 450/tan(radians(fov/2))
        result = []
        for bearing in range(-24, 25):
            azimuth = radians(bearing-turn)
            for step in range(2, 25):
                slope = tan(radians(step*.1))
                z = cos(azimuth)*cos(.08)-slope*sin(.08)
                x = 800+focal*sin(azimuth)/z
                y = 450-focal*(cos(azimuth)*sin(.08)+slope*cos(.08))/z
                result.append(image.getpixel((int(x),int(y))))
        return result
    base = samples("90",0)
    poses = [(f"walk-{i}",20*i/90,72) for i in range(15,91,15)]
    for name, angle, fov in poses + [("fov-55",0,55),("fov-100",0,100)]:
        error = mean(abs(a-b) for a,b in zip(base,samples(name,angle,fov)))
        print(name, "mean absolute Y8 error", round(error,3))
        assert error < 2.5


if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    comparison()
    horizon()
    west()
    for key in SEEDS:
        measure(key)
    occlusion()
    motion()
