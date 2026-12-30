"""Offline Stage 3D survey and galleries. Inputs are Godot plans and screenshots."""
import csv
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.ndimage import label, minimum_filter

root = Path("benchmarks/character")
out = Path("docs/character")
out.mkdir(exist_ok=True)
font = ImageFont.truetype("DejaVuSans.ttf", 16)


def sheet(name, entries, columns, width=420, height=420):
    canvas = Image.new("RGB", (columns*(width+12)+12, ((len(entries)+columns-1)//columns)*(height+56)+12), "#102e32")
    draw = ImageDraw.Draw(canvas)
    for j, (file, caption) in enumerate(entries):
        x = 12+j%columns*(width+12)
        y = 12+j//columns*(height+56)
        with Image.open(file) as image:
            canvas.paste(image.resize((width,height),Image.Resampling.LANCZOS),(x,y))
        draw.multiline_text((x+4,y+height+4),caption,fill="#ffe0a5",font=font)
    canvas.save(out/name, quality=91, subsampling=0)


def normalized(mask):
    y, x = np.nonzero(mask)
    _, axes = np.linalg.eigh(np.cov([x, y]))
    u = axes[:, -1]
    v = np.array([-u[1], u[0]])
    extents = np.ptp(np.stack([u, v]) @ np.stack((x,y)),axis=1)
    a, b = (np.mgrid[:96,:96]-47.5)*np.sqrt(len(x)/1600.)
    i = np.rint(x.mean()+u[0]*a+v[0]*b).astype(int)
    j = np.rint(y.mean()+u[1]*a+v[1]*b).astype(int)
    return mask[j.clip(0,511),i.clip(0,511)], max(extents)/min(extents)


def patches(mask):
    return np.bincount(label(mask)[0].ravel())[1:]*64


def assess(r):
    n = 512**2
    file = root/f"{r['seed']}.bin"
    h, soil, d, fresh, stream = np.fromfile(file,"<f4",5*n).reshape(5,512,512)
    land, wet, m, ridge, valley, hardness, access = np.fromfile(file,"u1",offset=20*n).reshape(7,512,512)
    assert np.array_equal(h>0,land>0) and np.isfinite(h).all() and -96<h.min() and h.max()<224
    assert (land>0).sum()*64==r['land'] and 4500000<=r['land']<=5500000
    main = land==1
    assert label(main)[1]==1 and r['main']>=.97*r['land'] and r['margin']>=96
    assert not r['invalid'] and r['screened'] and r['harbors']
    shape, aspect = normalized(land>0)
    slope = np.degrees(np.arctan(np.hypot(*np.gradient(h,8))))
    usable = main & (slope<12) & (d>40) & (soil>1.2) & (wet<128) & (fresh>=16) & (stream>=16)
    shore = patches(minimum_filter(usable & (d<120),3))
    farm = patches(minimum_filter(usable & (slope<8) & (h<45),3))
    # Narrow outer lobes separated by a morphological opening of the core.
    from scipy.ndimage import distance_transform_edt
    tips = patches(main & (distance_transform_edt(d<128)*8>144))
    marsh = patches((wet>=128) & (fresh>0))
    r.update(aspect=aspect, asymmetry=1-(shape & shape[::-1,::-1]).sum()/shape.sum(),
             compact=4*np.pi*r['land']/r['coast_m']**2, tips=(tips>6400).sum(),
             largest_tip=tips.max(initial=0), marsh=marsh.max(initial=0),
             summit_inland=d[int(r['summit_z']/8)+256,int(r['summit_x']/8)+256],
             mean_y=h[main].mean(), low_pct=(h[main]<40).mean()*100,
             gentle_pct=(slope[main]<8).mean()*100, steep_pct=(slope[main]>35).mean()*100,
             ridge_pct=(ridge[main]>70).mean()*100, valley_pct=(valley[main]>96).mean()*100,
             regional_sd=hardness[main].std()/255, moisture_sd=m[main].std()/255,
             usable_ha=minimum_filter(usable,3).sum()*.0064, farms=(farm>=10000).sum(),
             shore=(shore>=10000).sum(), reachable_pct=(access[main]>0).mean()*100,
             road_pct=(access[main]==1).mean()*100)
    return shape


def pairs(rows,shapes):
    # Binary intersection via matrix product. Both signs of the long axis.
    a = np.stack(shapes).reshape(len(rows),-1).astype('f')
    common = np.maximum(a@a.T,a@a[:,::-1].copy().T)
    area = a.sum(axis=1)
    overlap = common/(area[:,None]+area-common)
    np.fill_diagonal(overlap,0)
    i,j = np.unravel_index(overlap.argmax(),overlap.shape)
    print("IoU",overlap.sum()/len(rows)/(len(rows)-1),overlap.max(),rows[i]['seed'],rows[j]['seed'])
    for k,r in enumerate(rows):
        r.update(closest=rows[overlap[k].argmax()]['seed'],iou=overlap[k].max())


def survey():
    rows = [json.loads(line[7:]) for file in sorted(root.glob("[0-9]*.log"))
            for line in file.read_text().splitlines() if line.startswith("SURVEY ")]
    assert len(set(r['seed'] for r in rows))==len(rows)==504
    shapes = [assess(r) for r in rows]
    pairs(rows,shapes)
    with (out/"survey.csv").open("w") as file:
        writer = csv.DictWriter(file,fieldnames=rows[0],lineterminator="\n")
        writer.writeheader()
        for r in rows:
            writer.writerow({k:round(float(v),6) if isinstance(v,(float,np.floating)) else v for k,v in r.items()})
    defaults = [r for r in rows if r["group"]=="default"]
    for group in [defaults[:140],defaults,[r for r in rows if r["group"]=="held"],[r for r in rows if r["group"]=="extreme"]]:
        print(group[0]["group"],len(group))
        for k in group[0]:
            if isinstance(group[0][k],(int,float,np.number)):
                a = np.array([r[k] for r in group])
                print(k,*np.round([a.min(),a.mean(),np.median(a),np.percentile(a,95),a.max(),(a>0).sum(),a.sum()],4))
    def card(r):
        return root/f"{r['seed']}.png",f"{r['seed']}   ·   {r['character']}\n{r['summit']:.0f} m   ·   {r['bays']} bays   ·   {r['water_m2']/10000:.2f} ha fresh"
    sheet("atlas.jpg",list(map(card,defaults[:50])),5)
    for name,metric in [('water','largest'),('relief','summit'),('coast','coast_m'),('peninsulas','largest_tip'),('waterfront','terrace'),('contrast','wet_pct')]:
        selected = sorted(defaults,key=lambda r:r[metric])
        sheet(name+'.jpg',list(map(card,selected[-4:][::-1]+selected[:4])),4)
    for domain in ["geo","water"]:
        sheet(domain+"-pairs.jpg",[(root/"same.png","158   ·   All domains follow seed")]+[
            (root/f"{domain}{s}.png",f"158   ·   {domain} seed {s}") for s in [-887,433,1407]],2,512,512)


def landings():
    cards = []
    for file in sorted(root.glob("harbor-*.json")):
        seed = file.stem.split("-")[-1]
        sites = json.loads(file.read_text())
        image = Image.open(root/f"{seed}.png").convert("RGB")
        pen = ImageDraw.Draw(image)
        for x,z,u,v,area,usable in sites:
            if not usable:
                continue
            a,b = 256+x/8,256+z/8
            pen.line((a,b,256+u/8,256+v/8),"white",width=2)
            pen.ellipse((a-6,b-6,a+6,b+6),fill="#ffcc63" if area>=6400 else "#f3efe5",outline="#162f37",width=2)
        path = root/f"landing-{seed}.png"
        image.save(path)
        count = sum(s[4]>=6400 for s in sites)
        largest = max(s[4] for s in sites)
        cards.append((path,f"{seed}   ·   {count} qualifying landings (gold)\nBest connected screen   ·   {largest/10000:.2f} ha"))
    assert len(cards)==9
    sheet("landings.jpg",cards,3,512,512)


def gallery():
    overviews = []
    for seed in (155,157,158,160,162,*range(845301,845308)):
        files = [(Path(f"benchmarks/isle-{seed}-whole.jpg"),f"{seed}   ·   Overview")]
        overviews.append(files[0])
        for f in sorted(Path("benchmarks").glob(f"isle-{seed}-field-*.jpg")):
            files.append((f,f"{seed}   ·   {f.stem.split('-')[-1].title()}"))
        assert len(files)>=9
        sheet(f"scene-{seed}.jpg",files,3,640,360)
    sheet("overviews.jpg",overviews,3,640,360)


if __name__=="__main__":
    if "gallery" in sys.argv:
        gallery()
    elif "landings" in sys.argv:
        landings()
    else:
        survey()
