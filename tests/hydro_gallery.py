"""Offline Stage 3C paired regression and contact sheets. Run after hydro_survey.gd."""
import csv
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageOps
from scipy.ndimage import label, minimum_filter

root = Path("benchmarks/hydro")
out = Path("docs/hydrology")
out.mkdir(exist_ok=True)
font = ImageFont.truetype("DejaVuSans.ttf", 17)


def sheet(name, entries, columns, width, height):
    canvas = Image.new("RGB", (columns*(width+8)+8, ((len(entries)+columns-1)//columns)*(height+39)+8), "#122e33")
    draw = ImageDraw.Draw(canvas)
    for j, (file, caption) in enumerate(entries):
        x = 8 + j % columns*(width+8)
        y = 8 + j // columns*(height+39)
        with Image.open(file) as picture:
            if picture.width == picture.height and width>height:
                panel = Image.new("RGB",(width,height),"#154460")
                panel.paste(picture.resize((height,height)),((width-height)//2,0))
            else:
                panel = ImageOps.fit(picture, (width,height))
            canvas.paste(panel,(x,y))
        draw.text((x+6,y+height+7), caption, fill="#f6dfa5", font=font)
    canvas.save(out/name, quality=93, subsampling=0)


def patches(mask, size=3):
    components, _ = label(minimum_filter(mask,size))
    return np.bincount(components.ravel())[1:]*64


def survey():
    rows = [json.loads(line[7:]) for line in (root/"survey.log").read_text().splitlines() if line.startswith("SURVEY ")]
    assert [r["seed"] for r in rows] == list(range(845301,845441))
    for r in rows:
        seed = r["seed"]
        file = root/f"{seed}.bin"
        h, soil, d, fresh, stream = np.fromfile(file,"<f4",5*512**2).reshape(5,512,512)
        land, wet, m = np.fromfile(file,"u1",offset=20*512**2).reshape(3,512,512)
        ref = Path(f"benchmarks/geo/{seed}.bin")
        old = np.fromfile(ref,"<f4",512**2).reshape(512,512)
        assert np.array_equal(old>0,h>0) and np.array_equal(old[d<=44],h[d<=44])
        assert abs(old.max()-h.max())<.001 and np.max(np.abs(old-h))<=1.101
        slope = np.degrees(np.arctan(np.hypot(*np.gradient(h,8))))
        usable = (land==1)&(slope<12)&(d>40)&(soil>1.2)&(wet<128)&(fresh>=16)&(stream>=16)
        areas = patches(usable)
        farm = usable & (h<45) & (slope<8)
        r.update(dry_km2=(r["land"]-r["water_m2"])/1e6, ocean_km2=(4096**2-r["land"])/1e6,
                 main_pct=100*r["main"]/r["land"], usable_ha=areas.sum()/1e4,
                 farm_ha=patches(farm).sum()/1e4, farms=(patches(farm)>=10000).sum(),
                 pastures=(patches(usable & (h<60))>=10000).sum(),
                 gardens=(patches(farm & (m>82) & (m<178))>=2500).sum(),
                 orchards=(patches(usable & (soil>2) & (h<75) & (m<160))>=10000).sum(),
                 homes=((areas>=1000)&(areas<10000)).sum(),
                 villages=(patches(usable & (slope<10),5)>=20000).sum(),
                 shore=(patches(usable & (d<120))>=10000).sum(),
                 dry_pct=100*np.mean(m[land>0]<51))
    with (out/"survey.csv").open("w") as f:
        writer = csv.DictWriter(f,fieldnames=rows[0])
        writer.writeheader()
        for r in rows:
            writer.writerow({k:round(v,5) for k,v in r.items()})
    for field in rows[0]:
        a = np.array([r[field] for r in rows])
        print(field, np.round([a.min(),a.mean(),np.median(a),np.percentile(a,95),a.max(),a.sum(),(a>0).sum()],4))
    entries = []
    for r in rows[:25]:
        seed = r["seed"]
        entries.append((root/f"{seed}.png",f'{seed}   ·   {r["permanent"]} flowing   {r["seasonal"]} seasonal   {r["ponds"]} basins'))
    sheet("atlas.jpg",entries,5,420,420)
    pairs = []
    for r in sorted(rows,key=lambda row:row["water_m2"],reverse=True)[:6]:
        seed = r["seed"]
        pairs.extend([(Path(f"benchmarks/geo/{seed}.png"),f"{seed}   ·   Stage 3B"),
                      (root/f"{seed}.png",f'{seed}   ·   Stage 3C   ·   {r["water_m2"]:.0f} m² water')])
    sheet("pairs.jpg",pairs,4,480,480)


def gallery():
    for seed in range(155,163):
        scenes = []
        for label in ["Pond","Spring","Creek","Cascade","Outlet","Seasonal","Wetland","Meadow","Ridge"]:
            file = Path(f"benchmarks/isle-{seed}-hydro-{label}.jpg")
            if file.exists():
                title = {"Wetland":"Wetland suitability maximum", "Meadow":"Lowland meadow candidate",
                         "Ridge":"Weathered ridge", "Seasonal":"Seasonal bed and sediment",
                         "Spring":"Hillside source","Cascade":"Rocky grade break",
                         "Outlet":"Coastal outlet"}.get(label,label)
                scenes.append((file,f"{seed}   ·   {title}"))
        if len(scenes)%2:
            scenes.insert(0,(root/f"{seed}.png",f"{seed}   ·   Hydrology chart"))
        sheet(f"scene-{seed}.jpg",scenes,2,640,360)


if __name__=="__main__":
    gallery() if "gallery" in sys.argv else survey()
