"""Lay out paired Godot framebuffer reads, preserving the whole camera frame."""
import json
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw, ImageFont, ImageStat

SRC = Path('benchmarks/ground')
OUT = Path('docs/ground')
SHEETS = {
    'meadow': ('Meadow grass', ['155-Meadow','158-Turf','845643-Close','158-Near']),
    'dry': ('Dry hills', ['845310-Dry','845310-DryFoot','845310-Cliff']),
    'wet': ('Damp turf and wetland', ['845306-Wetland','845306-Wet','845306-Close']),
    'soil': ('Earth and clay', ['158-Earth','158-Excavation','158-CreekCut']),
    'sand': ('Sand and shell', ['158-Sand','845530-Sand','157-Sand','160-Sand']),
    'gravel': ('Mineral aggregate', ['158-Gravel','845530-Gravel','160-Gravel','158-Shingle']),
    'mixed': ('Mixed beaches', ['845530-Harbor','158-Shore','845530-Beach','845306-Beach','157-Shore']),
    'freshwater': ('Freshwater margins', ['158-Bank','158-Creek','845306-Creek','155-PondEdge','845571-PondEdge']),
    'contacts': ('Material contacts', ['845305-RockEdge','845305-Rock','158-Grass','158-Beach','158-Stream']),
    'excavation': ('Excavated sections', ['158-Excavation','845571-Excavation','158-SandCut','158-CreekCut']),
    'woodland': ('Woodland prototypes', ['158-Woodland']),
    'distance': ('Countryside', ['155-Valley','845305-Ridge','845643-Summit','845571-Pond','158-Overview']),
    'native': ('2880 × 1800', ['158-Turf','845530-Sand','845530-Gravel','158-Excavation']),
}
LABELS = {
    'Turf':'Meadow  ·  eye height 1.68 m', 'Near':'Meadow  ·  0.51 m detail',
    'PondEdge':'Waterline', 'Bank':'Creek bank', 'DryFoot':'Sunward slope',
    'Wet':'Wetland underfoot','RockEdge':'On the bluff','SandCut':'Beach cut',
    'CreekCut':'Stream margin cut','Woodland':'Lab  /  moss, needles, leaves, bark and roots',
    'Grass':'Lab  /  meadow, mature, straw, marsh', 'Earth':'Lab  /  humus, subsoil, clay, compacted soil',
    'Shingle':'Lab  /  fine, mixed, pebbles, wet', 'Stream':'Lab  /  silt, clay, river gravel, humus',
}


def font(px, bold=False):
    return ImageFont.truetype('DejaVuSans-Bold.ttf' if bold else 'DejaVuSans.ttf',px)


def plate(name, title, sites):
    native = name == 'native'
    mode = 'native' if native else 'full'
    w = 1280 if len(sites)<=4 else 1056
    h = w*10//16 if native else w*9//16
    board = Image.new('RGB',(w*2+72,136+len(sites)*(h+64)),'#102f33')
    draw = ImageDraw.Draw(board)
    draw.text((30,19),'ISLAND     /     04B       •       '+title, fill='#ffda99', font=font(32,True))
    for column,label in enumerate(['A     Salish    /    4A.1','B     Salish    /    4B']):
        x = 30+column*(w+12)
        draw.text((x,78),label,fill='#ceebe1',font=font(26,True))
        for j,site in enumerate(sites):
            y = 128+j*(h+64)
            seed,key = site.split('-')
            image = Image.open(SRC/f'{mode}-{site}-{column}.png').convert('RGB')
            assert image.size == ((2880,1800) if native else (1600,900))
            board.paste(image.resize((w,h), Image.Resampling.LANCZOS),(x,y))
            caption = 'Lab  /  sand, shell, gray, saturated' if site=='158-Beach' else LABELS.get(key,key)
            draw.text((x+1,y+h+10),seed+'     /     '+caption,fill='#f4ebd9',font=font(22))
    board.save(OUT/(name+'.jpg'),quality=95,subsampling=0)


def verify():
    archive = Path('benchmarks/art/salish-0-a1.log')
    if archive.exists():
        def poses(path):
            return {line for line in path.read_text().splitlines() if line.startswith('POSE ')}
        old = poses(archive)
        new = poses(Path('benchmarks/art/ground-0.log'))
        assert len(old)==28 and old<=new,old-new
        print('Matched all 28 archived poses')
    for mode in ['full','native']:
        images = sorted(SRC.glob(mode+'-*-*-0.png'))
        for a in images:
            b = a.with_name(a.name.replace('-0.png','-1.png'))
            left,right = [Image.open(f).convert('RGB') for f in (a,b)]
            delta = ImageStat.Stat(ImageChops.difference(left,right)).mean
            print(a.stem,'mean RGB difference',round(sum(delta)/3,3))
            assert max(delta)>.01,a
        print(mode,len(images),'pairs')


def viewer():
    pairs = []
    for path in sorted(SRC.glob('*-*-*-0.png')):
        mode,seed,site,_ = path.stem.split('-')
        if mode not in ('full','native'):
            continue
        label = 'Lab  /  Beach' if seed=='158' and site=='Beach' else LABELS.get(site,site)
        size = '1600 × 900' if mode=='full' else '2880 × 1800'
        pairs.append([path.stem[:-2],f'{seed}   /   {label}   ·   {size}'])
    template = Path(__file__).with_name('ground_compare.html').read_text()
    (SRC/'index.html').write_text(template.replace('__ISLAND_PAIRS__', json.dumps(pairs)))


if __name__=='__main__':
    OUT.mkdir(exist_ok=True)
    verify()
    viewer()
    for name, (title, sites) in SHEETS.items():
        plate(name,title,sites)
