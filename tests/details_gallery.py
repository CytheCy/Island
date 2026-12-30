"""Arrange full Godot framebuffers. Keep live island poses separate from bench samples."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageOps, ImageChops, ImageStat
from ground_gallery import font

ROOT = Path('benchmarks/details')
OUT = Path('docs/details')
FAMILIES = ['Pebble', 'Flat beach stone', 'Angular stone', 'Fracture', 'Embedded rock',
            'Gravel', 'Soil clump', 'Shell fragment', 'Complete shell', 'Worn shell',
            'Sea glass', 'Driftwood', 'Twig', 'Bark', 'Leaf', 'Needles', 'Pinecone',
            'Moss', 'Organic debris']
SHEETS = {
    'sand': ('Sand and shell lines', ['158-Sand', '845530-Sand', '157-Sand', '160-Sand']),
    'stones': ('Pebble and gravel shores', ['158-Gravel', '845530-Gravel', '157-Gravel', '160-Gravel']),
    'coast': ('Wrack and shells at ground level', ['158-Sand8','158-Sand11','160-Sand8','845530-Sand11']),
    'angles': ('At ground level', ['158-Gravel1','158-Summit2','158-Turf12','845306-Bank1']),
    'shore': ('From the landing', ['158-Shore', '157-Shore','845530-Beach']),
    'grass': ('Meadow and dry country', ['155-Meadow','158-Turf','845310-DryFoot','845643-Close']),
    'rock': ('Rock and mountain', ['845305-RockEdge','845305-RockEdge1','845310-DryFoot2','158-Summit','845643-Summit2']),
    'water': ('Stream, pond and lake margins', ['158-Bank','845306-Bank','155-PondEdge','845571-PondEdge']),
    'wet': ('Wetland', ['845306-Wetland','845306-Wet','845306-Close']),
    'cuts': ('Excavation and banks', ['158-Excavation','158-SandCut','158-CreekCut','845571-Excavation']),
    'bench': ('Controlled grouping studies', ['158-Woodland','158-Shingle','158-Stream','158-Grass']),
    'distance': ('Distance and scale', ['155-Valley','845305-Ridge','158-Overview'])
}


def board(title, cols, rows, w, h):
    sheet = Image.new('RGB', (cols*(w+16)+40, rows*(h+58)+112), '#112f32')
    pen = ImageDraw.Draw(sheet)
    pen.text((26,18), 'ISLAND     /     04B.1      •      '+title, font=font(32,True), fill='#ffdb9f')
    return sheet, pen


def paste(sheet, pen, path, caption, col, row, w, h):
    x, y = 26+col*(w+16), 92+row*(h+58)
    with Image.open(path) as frame:
        assert frame.size == (1600,900)
        sheet.paste(ImageOps.contain(frame,(w,h),Image.Resampling.LANCZOS),(x,y))
    pen.text((x,y+h+10),caption,font=font(22),fill='#e2f1e7')


def main():
    OUT.mkdir(exist_ok=True)
    pairs = sorted(ROOT.glob('full-*-*-0.png'))
    assert len(pairs)>=59
    for before in pairs:
        after = before.with_name(before.name.replace('-0.png','-1.png'))
        a,b = [Image.open(f).convert('RGB') for f in (before,after)]
        delta = ImageStat.Stat(ImageChops.difference(a,b)).mean
        print(before.stem, round(sum(delta)/3,4))
    old = Path('benchmarks/art/ground-0.log')
    if old.exists():
        def poses(path):
            return {line for line in path.read_text().splitlines() if line.startswith('POSE ')}
        ref = poses(old)
        current = poses(Path('benchmarks/art/details-0.log'))
        print('Matching archived poses',len(ref & current),'of',len(ref))
        assert ref <= current
    for j in range(2):
        start,end = [(0,10),(10,19)][j]
        sheet, pen = board('Variation study    /    enlarged',2,5,960,540)
        for i in range(start,end):
            paste(sheet,pen,ROOT/f'object-{i:02d}.png',FAMILIES[i],i%2,(i-start)//2,960,540)
        sheet.save(OUT/f'library-{j+1}.jpg',quality=94,subsampling=0)
    for name,(title,sites) in SHEETS.items():
        sheet,pen = board(title,2,len(sites),1440,810)
        for row,site in enumerate(sites):
            for col,caption in enumerate(['4B    /    Materials','4B.1    /    Medium']):
                paste(sheet,pen,ROOT/f'full-{site}-{col}.png',caption+'      •      '+site,col,row,1440,810)
        sheet.save(OUT/(name+'.jpg'),quality=95,subsampling=0)


if __name__=='__main__':
    main()
