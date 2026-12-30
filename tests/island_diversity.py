"""Offline analysis of Godot's actual planning grids. Requires NumPy and Pillow."""
import csv
import json
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

root = Path("benchmarks")
out = Path("docs/islands")
out.mkdir(exist_ok=True)
rows = []
shapes = []
sheet = Image.new("RGB", (1800, 2010), "#102f32")
pen = ImageDraw.Draw(sheet)
font = ImageFont.truetype("DejaVuSans.ttf", 18)
small = ImageFont.truetype("DejaVuSans.ttf", 15)


def normalized(mask):
    # Center and scale to equal area, then align to the principal axis.
    y, x = np.nonzero(mask)
    _, axes = np.linalg.eigh(np.cov([x, y]))
    u = axes[:, -1]
    v = np.array([-u[1], u[0]])
    coords = np.stack((x, y))
    extents = np.ptp(np.stack([u, v]) @ coords, axis=1)
    a, b = np.mgrid[-56:56, -56:56] * np.sqrt(len(x) / 2000)
    i = np.rint(x.mean() + u[0]*a + v[0]*b).astype(int)
    j = np.rint(y.mean() + u[1]*a + v[1]*b).astype(int)
    return mask[j.clip(0, 511), i.clip(0, 511)], max(extents)/min(extents)


for line in (root/"plans.log").read_text().splitlines():
    if not line.startswith("PLAN "):
        continue
    meta, plan, draw, settings = json.loads(line[5:])
    seed = meta["seed"]
    h = np.fromfile(root/f"{seed}.rf", dtype="<f4").reshape(512, 512)
    mask = h > 0
    assert int(mask.sum())*64 == meta["area"]
    shape, aspect = normalized(mask)
    shapes.append(shape)
    record = {k: v for k, v in meta.items() if isinstance(v, (int, float))}
    record.update(aspect=round(aspect, 4), plan_ms=plan, draw_ms=draw, total_ms=plan+draw)
    for step in [4, 2]:
        fine = Image.fromarray(h).resize((4096//step,)*2, Image.Resampling.BILINEAR)
        record[f"area_{step}m"] = int(np.count_nonzero(np.asarray(fine)>0))*step**2
        record[f"error_{step}m"] = abs(record[f"area_{step}m"]-meta["area"])
    if len(rows)<25:
        x = len(rows)%5*360+10
        y = len(rows)//5*402+10
        sheet.paste(Image.open(root/f"{seed}.png").resize((340,340)), (x,y))
        pen.text((x,y+344), f"{seed}    ·    {meta['area']/1e6:.3f} km²", "#ffda97", font)
        pen.text((x,y+367), f"{meta['width']} × {meta['length']} m", "#cee6db", small)
    rows.append(record)

assert len(rows)>=100
sheet.save(out/"atlas.jpg",quality=93)
with (out/"survey.csv").open("w") as f:
    writer = csv.DictWriter(f, fieldnames=rows[0], lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
for field in rows[0]:
    values = np.array([r[field] for r in rows])
    print(field, "min/mean/median/p95/max", values.min(), round(values.mean(),4),
          *np.percentile(values,[50,95,100]))
pairs = []
for i, a in enumerate(shapes):
    for j, b in enumerate(shapes[:i]):
        iou = max((a & c).sum()/(a | c).sum() for c in (b,b[::-1,::-1]))
        pairs.append((float(iou),rows[i]["seed"],rows[j]["seed"]))
print("closest",max(pairs),"mean",np.mean([p[0] for p in pairs]))
print("lowest main",min(r["main"]/r["area"] for r in rows))
print("retries",sum(r["attempt"] for r in rows),"first pass",sum(r["attempt"]==0 for r in rows))
print("under 2s",sum(r["total_ms"]<2000 for r in rows))
