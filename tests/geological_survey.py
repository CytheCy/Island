"""Compare fresh v1 and v2 outputs on identical XZ grids."""
import csv
import json
from pathlib import Path
import numpy as np
from scipy.ndimage import label, maximum_filter, minimum_filter
from PIL import Image, ImageDraw, ImageFont

root = Path("benchmarks/geo")
out = Path("docs/geology")
out.mkdir(exist_ok=True)
rows = []
font = ImageFont.truetype("DejaVuSans.ttf", 18)


def records(prefix, tag):
    for line in (root / (prefix+".log")).read_text().splitlines():
        if line.startswith(tag+" "):
            yield json.loads(line.split(" ",1)[1])


def components(mask):
    labels, _ = label(mask)
    return np.sort(np.bincount(labels.ravel())[1:]*64)[::-1]


def slope(h, step=8):
    return np.degrees(np.arctan(np.hypot(*np.gradient(h,step))))


def analyze(meta, path, times, draw, visible, old):
    seed = meta["seed"]
    file = root / f"{seed}.bin"
    h, rock, soil, d = np.fromfile(file, "<f4", 4*512**2).reshape(4,512,512)
    land, peak, valley, ridge = np.fromfile(file, "u1", offset=16*512**2).reshape(4,512,512)
    a = np.fromfile(root/f"old-{seed}.rf","<f4").reshape(512,512)
    mask = land>0
    assert np.array_equal(mask,a>0) and np.array_equal(h>0,mask)
    assert np.array_equal(h[d<=44],a[d<=44])
    assert all(meta[k]==old[k] for k in ("area","main","harbors","margin","attempt","coast","bays"))
    assert h.min()>-96 and 100<=h.max()<=205
    s = slope(h)
    vals = h[mask]
    def fraction(test):
        return 100*np.mean(test[mask])
    usable = (land==1)&(s<12)&(d>40)&(soil>1.2)
    # Require a 24 m neighborhood, then count distinct four-connected patches.
    patches = components(minimum_filter(usable,3))
    farm = components(minimum_filter(usable & (h<45) & (s<8),3))
    # Access proxies count only connected footprints. Do not create road geometry.
    orchards = components(minimum_filter(usable & (soil>2) & (h<75),3))
    villages = components(minimum_filter(usable & (s<10),5))
    roads = components((land==1) & (s<14) & (d>12))
    walking = components((land==1) & (s<30) & (d>12))
    settlements = components(minimum_filter(usable & (d<120),3))
    peaks = (maximum_filter(h,27)==h)&(h>h.max()*.72)
    return dict(seed=seed,km2=meta["area"]/1e6,main_pct=100*meta["main"]/meta["area"],
        harbors=meta["harbors"],retries=meta["attempt"],old_max=a.max(),old_mean=a[mask].mean(),
        old_under8=fraction(slope(a)<8),old_under20=fraction(slope(a)<20),
        summit=h.max(),mean=vals.mean(),median=np.median(vals),p90=np.percentile(vals,90),
        low40=fraction(h<40),high80=fraction(h>=80),under8=fraction(s<8),under20=fraction(s<20),
        over35=fraction(s>35),over49=fraction(s>49),rock=fraction(rock>=.77),
        valley=fraction(valley>96),ridge=fraction(ridge>70),massif=fraction(peak>96),
        approach_cells=path,sea_samples=visible["sea"],land_samples=visible["land"],
        usable_ha=patches.sum()/10000,largest_ha=max(patches,default=0)/10000,
        sites_1ha=sum(patches>=10000),farms_1ha=sum(farm>=10000),
        orchards_1ha=sum(orchards>=10000),villages_2ha=sum(villages>=20000),
        road_network_ha=max(roads,default=0)/10000,walking_ha=max(walking,default=0)/10000,
        homes=sum((patches>=1000)&(patches<10000)),shore_1ha=sum(settlements>=10000),
        coastal_ha=((d<120)&usable).sum()*.0064,axis_deg=np.degrees(meta["strike"]),
        high_peaks=peaks.sum(),summit_setback=d[np.unravel_index(h.argmax(),h.shape)],
        total_ms=sum(times.values())+draw,draw_ms=draw,**times)


def maps(name, entries, cols):
    image = Image.new("RGB",(cols*358,((len(entries)+cols-1)//cols)*385),"#102f32")
    pen = ImageDraw.Draw(image)
    for i,(file,caption) in enumerate(entries):
        x,y=i%cols*358+8,i//cols*385+8
        image.paste(Image.open(root/file).resize((342,342),Image.Resampling.LANCZOS),(x,y))
        pen.text((x+4,y+347),caption,"#ffda97",font)
    image.save(out/name,quality=93)


if __name__=="__main__":
    previous = {m["seed"]:m for m,*_ in records("old","PLAN")}
    for m,*args in records("new","GEO"):
        row = analyze(m,*args,previous[m["seed"]])
        rows.append({k:round(float(v),4) if isinstance(v,(float,np.floating)) else int(v) for k,v in row.items()})
    assert len(rows)==120
    with (out/"survey.csv").open("w") as f:
        writer=csv.DictWriter(f,fieldnames=rows[0])
        writer.writeheader()
        writer.writerows(rows)
    for k in rows[0]:
        v = [r[k] for r in rows]
        print(k,*np.round([min(v),np.mean(v),np.median(v),np.percentile(v,95),max(v)],3))
    maps("atlas.jpg",[(f"{r['seed']}.png", f"{r['seed']}    ·    {r['summit']:.0f} m    ·    {r['km2']:.2f} km²") for r in rows[:25]],5)
    maps("pairs.jpg",[(f"{prefix}{r['seed']}.png",f"{stage}    ·    {r['seed']}    ·    {r[key]:.0f} m")
        for r in rows[:6] for prefix,stage,key in [("old-","3A","old_max"),("","3B","summit")]],4)
