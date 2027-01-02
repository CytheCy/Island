#!/usr/bin/env python3
"""Run a disposable 4C.1 fixture. Never pass an existing user data directory."""
import argparse
import json
import os
import platform
from pathlib import Path
import subprocess
import sys
import tempfile
import time

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'benchmarks/world'
BASE = dict(platform=0, plants=0, crops=0, trees=0, foliage=0, ground=0, buildings=0, interior=0, objects=10000,
            humans=300, animals=500, robots=100, vehicles=150, boats=30,
            people=0, herd=0, machines=0, traffic=0, vessels=0,
            hz=20, nav=4, animation=20, shadows=1, view=1024, density=100,
            cutout=1, moving=1, speed=0, lights=0, skin=1, checkpoint=0,
            timing=0, rss=1536)
CASES = {
    'A': dict.fromkeys('objects humans animals robots vehicles boats hz nav animation'.split(), 0),
    'B': dict(plants=3000000, trees=150000, foliage=1200, ground=12000),
    'C': dict(crops=300000, plants=300000, trees=50000, foliage=90, ground=4000, buildings=6, herd=24,
              people=5, traffic=4, machines=4, density=65),
    'D': dict(trees=50000, foliage=60, buildings=30, people=25, machines=10, traffic=15, herd=10),
    'E': dict(trees=50000, foliage=40, buildings=50, people=60, machines=20, traffic=30, vessels=10),
    'F': dict(buildings=8, interior=400, people=6, lights=4, traffic=4),
    'G': dict(trees=50000, plants=300000, people=12, herd=4, machines=6, traffic=6, speed=50, checkpoint=10),
    'retention': dict(speed=80),
    'explore': dict(speed=80, checkpoint=60),
    'H': dict(plants=3000000, crops=300000, trees=150000, humans=1000, animals=3000, robots=500, vehicles=500, boats=150,
              objects=100000, foliage=300, buildings=60, people=100, machines=40,
              traffic=50, herd=40, vessels=15, nav=20),
}
LIMIT = dict(platform=1, plants=3000000, crops=300000, trees=150000, foliage=3000, ground=50000, buildings=400, interior=2000,
             objects=100000, humans=1000, animals=3000, robots=500, vehicles=500, boats=150,
             people=300, herd=200, machines=150, traffic=150, vessels=50, hz=60,
             nav=100, animation=60, shadows=1, view=2048, density=300, cutout=1,
             moving=1, speed=80, lights=8, skin=1, checkpoint=300, timing=1, rss=3072)


def read(path):
    try:
        return path.read_text().strip()
    except OSError:
        return None


def counters(pid):
    # A single DRM client can appear under multiple file descriptors.
    proc = Path(f'/proc/{pid}')
    clients = {}
    for fd in (proc/'fdinfo').glob('*'):
        fields = dict(line.split(':',1) for line in (read(fd) or '').splitlines()
                      if line.startswith('drm-'))
        if 'drm-engine-render' in fields and 'drm-client-id' in fields:
            ident = (fields.get('drm-pdev'), fields['drm-client-id'])
            clients[ident] = int(fields['drm-engine-render'].split()[0])
    record = {'unix': time.time(), 'render_ns': sum(clients.values()) if clients else None}
    sched = read(proc/'task'/str(pid)/'schedstat')
    if sched:
        runtime, delay, _ = map(int, sched.split())
        record.update(runtime_ns=runtime, runqueue_ns=delay)
    main = read(proc/'task'/str(pid)/'stat')
    if main:
        fields = main.rsplit(')',1)[1].split()
        record['main_ticks'] = int(fields[11])+int(fields[12])
    return record


def run(args):
    cfg = BASE | CASES.get(args.case, {})
    for item in args.options:
        key, _, value = item.partition('=')
        if key not in LIMIT or not value.isdecimal() or int(value) > LIMIT[key]:
            sys.exit(f'Invalid setting {item}. Limits {LIMIT}')
        cfg[key] = int(value)
    for active, total in zip(('people','herd','machines','traffic','vessels','foliage','interior'),
                             ('humans','animals','robots','vehicles','boats','trees','objects')):
        if cfg[active] > cfg[total]:
            sys.exit(f'{active} exceeds {total}')
    if cfg['view'] not in (1024, 2048) or cfg['density'] < 25 or cfg['rss'] < 512:
        sys.exit('Use view=1024/2048, density>=25, rss>=512')
    cfg.update(case=args.case, duration=args.seconds, cycles=args.cycles, capture=int(args.capture))
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT.parent / '.gdignore').touch()
    name = f'{args.case}-{time.time_ns()}'
    cmd = ['./run.sh']
    if args.case == 'test':
        cmd += ['--headless', '-s', 'tests/world/check.gd', '--', json.dumps(BASE | CASES['G'])]
    else:
        cmd += ['--rendering-method', args.renderer, '--resolution', args.size]
        if args.off:
            cmd.append('--disable-vsync')
        if args.fullscreen:
            cmd.append('--fullscreen')
        if args.wayland:
            cmd += ['--display-driver','wayland']
        cmd += ['--', '--island', 'render' if args.case in ('render','gallery') else 'world', json.dumps(cfg), name]
    with tempfile.TemporaryDirectory() as home, (OUT / (name+'.jsonl')).open('w') as data, \
            (OUT / (name+'.log')).open('w') as log:
        env = dict(os.environ, XDG_DATA_HOME=home, ISLAND_TEST_HOME=home)
        def emit(row):
            print(json.dumps(row), file=data, flush=True)
        emit(dict(command=cmd, config=cfg, clock_ticks=os.sysconf('SC_CLK_TCK'), host=dict(
            model=read(Path('/sys/class/dmi/id/product_name')), kernel=platform.release(),
            cpu=next((line.split(':')[-1].strip() for line in Path('/proc/cpuinfo').read_text().splitlines()
                      if line.startswith('model name')), None),
            ram=Path('/proc/meminfo').read_text().splitlines()[0], desktop=os.getenv('XDG_CURRENT_DESKTOP'),
            session=os.getenv('XDG_SESSION_TYPE'), tuned=read(Path('/etc/tuned/active_profile')))))
        print(data.name, flush=True)
        p = subprocess.Popen(cmd, cwd=ROOT, env=env, stdout=log, stderr=subprocess.STDOUT)
        deadline = time.monotonic() + (args.seconds+100)*args.cycles + 120
        zones = [d for d in Path('/sys/class/thermal').glob('thermal_zone*')
                 if read(d/'type') == 'x86_pkg_temp']
        supplies = list(Path('/sys/class/power_supply').glob('*/online'))
        try:
            while p.poll() is None:
                if time.monotonic() > deadline:
                    sys.exit('Timeout')
                stat = read(Path(f'/proc/{p.pid}/stat'))
                if stat:
                    values = stat.rsplit(')',1)[1].split()
                    rss = int(values[21])*os.sysconf('SC_PAGE_SIZE')/1048576
                    emit(dict(**counters(p.pid), time=time.monotonic(), cpu_ticks=int(values[11])+int(values[12]),
                              rss=rss, profile=read(Path('/sys/firmware/acpi/platform_profile')), ac=[read(f) for f in supplies],
                              package_mC=[read(d/'temp') for d in zones]))
                    if rss > cfg['rss']:
                        sys.exit('RSS cutoff')
                try:
                    p.wait(timeout=1)
                except subprocess.TimeoutExpired:
                    pass
        finally:
            if p.poll() is None:
                p.terminate()
                try:
                    p.wait(5)
                except subprocess.TimeoutExpired:
                    p.kill()
                    p.wait()
        lines = Path(log.name).read_text().splitlines()
        for line in lines:
            if line.startswith('WORLD {'):
                row = json.loads(line[6:])
                emit(row)
                if 'trace' not in row:
                    print(line)
        if p.returncode or not any(s.startswith('WORLD PASS') for s in lines) or any(
                'ERROR:' in s or 'leaked' in s for s in lines):
            sys.exit('\n'.join(lines[-15:]) or 'No output')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('case', choices=[*CASES, 'test', 'render', 'gallery'])
    parser.add_argument('options', nargs='*', metavar='key=value')
    parser.add_argument('--seconds', type=int, default=15)
    parser.add_argument('--cycles', type=int, default=1)
    parser.add_argument('--renderer', choices=['gl_compatibility','mobile','forward_plus'], default='gl_compatibility')
    parser.add_argument('--size', default='1600x900', choices=['1600x900','1920x1080','2880x1800'])
    for flag in ('off','wayland','fullscreen','capture'):
        parser.add_argument('--'+flag, action='store_true')
    options = parser.parse_intermixed_args()
    maximum = 7200 if options.case=='explore' else 1800
    visits = 60 if options.case == 'retention' else 5
    if not 1 <= options.seconds <= maximum or not 1 <= options.cycles <= visits:
        parser.error(f'Use 1–{maximum} seconds and 1–{visits} visits')
    if options.case == 'gallery':
        options.cycles = 4
    run(options)
