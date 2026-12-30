"""Bake seamless, linear data masks for Salish (offline only)."""
from pathlib import Path
import math
import random
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import gaussian_filter, zoom
from scipy.spatial import cKDTree

DEST = Path(__file__).resolve().parents[1] / 'art' / 'ground'
N = 1024  # 4 m tile, 256 pixels per meter
rng = random.Random(4913)
noise = np.random.default_rng(4913)
y, x = np.mgrid[:N, :N]


def field(period, size=N):
    grid = noise.normal(size=(period, period))
    a = zoom(grid, size/period, mode='grid-wrap', grid_mode=True, order=3)
    return (a-a.mean())/a.std()


def blur(a, sigma):
    return gaussian_filter(np.asarray(a,dtype=float), sigma, mode='wrap')


def bake(name, *channels):
    pixels = np.stack(channels, axis=-1)
    Image.fromarray(np.clip(pixels.round(), 0, 255).astype('uint8')).save(DEST / (name+'.png'))


def canvas(base=128):
    return Image.new('L', (N, N), base)


def polygon(layer, px, py, heading, shape, value):
    c, s = math.cos(heading), math.sin(heading)
    points = [(px+c*a-s*b, py+s*a+c*b) for a, b in shape]
    draw = ImageDraw.Draw(layer)
    for i in range(math.floor(min(a for a,b in points)/N), math.floor(max(a for a,b in points)/N)+1):
        for j in range(math.floor(min(b for a,b in points)/N), math.floor(max(b for a,b in points)/N)+1):
            draw.polygon([(round(a-i*N), round(b-j*N)) for a,b in points], fill=int(value))


def strokes(count, length, width, tuft):
    layer = canvas()
    for _ in range(count):
        px, py, angle = rng.random()*N, rng.random()*N, rng.random()*math.tau
        for j in range(rng.randint(1, tuft)):
            a, b = length*rng.uniform(.35,1.25), width*rng.uniform(.45,1.3)
            shape = [(-a*.54,0),(-a*.18,b*.5),(a*.4,b*.27),(a*.55,-b*.3),(-a*.27,-b*.45)]
            polygon(layer,px+j*3,py+j*2,angle+rng.uniform(-.58,.58),shape,
                    128+rng.choice([-1,1])*rng.randint(43,124))
    return blur(layer,.5)-128


def edges(count):
    seeds = noise.random((count,2))*N
    pts = np.stack(((x+5*field(40))%N,(y+5*field(40))%N),axis=-1)
    distances, _ = cKDTree(seeds, boxsize=N).query(pts, k=2)
    return np.maximum(0,1-(distances[:,:,1]-distances[:,:,0])/2.4)


def gravel():
    tone, hue, relief = canvas(), canvas(), canvas(0)
    for count, radius in [(18700,5),(3000,10),(640,21)]:
        for _ in range(count):
            px, py = rng.random()*N, rng.random()*N
            angle = rng.random()*math.tau
            a = radius*rng.uniform(.46,1.28)
            b = a*rng.uniform(.46,.97)
            n = rng.randint(5,10)
            outline = [(a*math.cos(i*math.tau/n)*rng.uniform(.8,1.1),
                        b*math.sin(i*math.tau/n)*rng.uniform(.85,1.12)) for i in range(n)]
            v, h = rng.choice([(97,57),(64,90),(137,185),(174,145),(158,66),(199,177),(112,209)])
            polygon(tone,px+1,py+1,angle,outline,33)
            polygon(tone,px,py,angle,outline,v+rng.randint(-17,16))
            polygon(hue,px,py,angle,outline,h)
            polygon(relief,px,py,angle,outline,40+6*a)
    height = blur(relief,1.35)+blur(relief,3)
    dx, dy = [(np.roll(height,1,i)-np.roll(height,-1,i))*.9 for i in (1,0)]
    bake('shingle',blur(tone,.45)+.42*dx+.57*dy,blur(hue,.6),128+dx,128+dy)


def make():
    # Two independent broad washes and finer broken edges, all periodic.
    bake('wash',*[128+37*field(8,512)+18*field(19,512)+9*field(48,512)+5*field(114,512)
                  for _ in range(4)])
    patch = np.clip(.63+.32*field(9),.18,1)
    grit = noise.normal(size=(N,N))
    grass = strokes(4800,21,4,5)*patch + strokes(7200,10,2,3)*.72
    earth = 16*field(32)+18*field(132)+16*grit+strokes(2700,8,5,2)*.62
    cracks = edges(470)*np.clip(field(9),0,1)
    # Curved, intermittent wavelets with a whole number of cycles across the tile.
    phase = math.tau*(y*18+x*5)/N+field(4)*3+field(11)*.6
    ripple = np.sin(phase)*np.clip(.42+field(4)*.51,0,1)
    sand = 29*grit+10*field(175)+20*ripple
    shells = strokes(950,9,5,2)
    bake('marks',128+grass+12*field(53),128+earth-79*cracks,128+sand,128+shells)
    gravel()
    roots = blur(edges(24),2.2)*np.clip(field(4)+.4,0,1)
    bake('duff',128+strokes(5000,29,2,4),128+strokes(1350,19,10,3),
         128+strokes(1100,31,8,2)-255*roots,128+19*field(56)+25*field(126)+15*field(235))


if __name__ == '__main__':
    make()
