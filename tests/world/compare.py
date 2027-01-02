#!/usr/bin/env python3
"""Run identical short workloads on each host, or summarize retained JSONL."""
import argparse
import json
import os
import platform
import subprocess
import sys
import time
from pathlib import Path

from lab import ROOT, OUT, read
from summary import summarize


def report(path):
    rows = [json.loads(s) for s in path.read_text().splitlines()]
    hardware = next(r for r in rows if 'renderer' in r)
    hardware['host'] = rows[0].get('host')
    hardware['profiles'] = sorted({r['profile'] for r in rows if r.get('profile')})
    log = read(path.with_suffix('.log')) or ''
    hardware['driver'] = next((line for line in log.splitlines()
                               if line.startswith(('OpenGL API', 'Vulkan '))), None)
    samples = [r for r in rows if 'cpu_ticks' in r]
    traces = []
    visits = 0
    entry = result = None
    for row in rows:
        if 'cycle' in row:
            entry = row
        if 'trace' in row:
            traces.append(row)
        if 'fps' in row:
            result = row
        if 'exit_stats' not in row:
            continue
        if not result or not entry:
            raise ValueError(f'Incomplete visit in {path}')
        stats = summarize(traces, samples, result, rows[0]['clock_ticks'])
        peaks = {key: max(t[key] for t in traces) for key in
                 ('contacts','meshes','hulls','instances','resources')}
        for key in ('native','details','rocks'):
            peaks[key] = list(map(max, zip(*(t[key] for t in traces))))
        peaks['main_jobs'] = max(t['jobs']['main_thread'] for t in traces)
        visits += 1
        yield dict(file=path.name, **hardware, **entry, **stats,
                   ac=sorted(set(tuple(s['ac']) for s in samples)), sampled_peaks=peaks,
                   lifecycle=traces[-1]['lifecycle'], boulders=traces[-1]['boulders'],
                   exit=row, **{k: result.get(k) for k in ('over25','over33','over100','rays','misses',
                                'patch_misses','swept_hits','edge_misses','unmeshed','travel',
                                'shape_misses','regions','exact_retries','peak_publish','peak_worker',
                                'longest','elapsed_ms')})
        traces.clear()
        entry = result = None
    if traces or entry or result or visits != rows[0]['config']['cycles']:
        raise ValueError(f'Incomplete visit in {path}')


def launch(args):
    cases = [['A','--off','--cycles','2','--seconds','15'],
                 ['G','checkpoint=60','--seconds','90'],
                 ['G','speed=80','--off','--seconds','20']]
    if args.pacing:
        cases.append(['G','checkpoint=60','--seconds','90','--off'])
    for case in cases:
        command = [sys.executable, 'tests/world/lab.py', *case]
        if args.wayland:
            command.append('--wayland')
        proc = subprocess.run(command, cwd=ROOT, check=True, stdout=subprocess.PIPE, text=True)
        path = Path(proc.stdout.splitlines()[0])
        print(path.name, flush=True)
        yield path


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('files', nargs='*', type=Path)
    parser.add_argument('--wayland', action='store_true')
    parser.add_argument('--pacing', action='store_true', help='add matched 90 s uncapped G50')
    args = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    output = OUT / f'comparison-{time.time_ns()}.json'
    data = {'visits': []}
    if not args.files:
        data.update(kernel=platform.release(), model=read(Path('/sys/class/dmi/id/product_name')),
                    cpu=next(s.split(':')[-1].strip() for s in Path('/proc/cpuinfo').read_text().splitlines()
                             if s.startswith('model name')),
                    ram=Path('/proc/meminfo').read_text().splitlines()[0],
                    profile=read(Path('/sys/firmware/acpi/platform_profile')),
                    tuned=read(Path('/etc/tuned/active_profile')),
                    desktop=os.getenv('XDG_CURRENT_DESKTOP'), session=os.getenv('XDG_SESSION_TYPE'),
                    revision=subprocess.check_output(['git','describe','--always','--dirty'], cwd=ROOT, text=True).strip(),
                    godot=subprocess.check_output(['./run.sh','--version'], cwd=ROOT, text=True).strip())
    for path in args.files or launch(args):
        data['visits'].extend(report(path))
    output.write_text(json.dumps(data, indent=2)+'\n')
    for v in data['visits']:
        print(f"{v['file']} {v['size']} sync={v['vsync']} {v['fps']:.2f} FPS "
              f"p50/p95/p99 {v['p50']}/{v['p95']}/{v['p99']} ms "
              f"peak {v['peak_mib']:.1f} MiB")
    print(output)
