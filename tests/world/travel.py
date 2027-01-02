"""Summarize a completed TRAVEL=1 log without treating a ray as driving clearance."""
import json
from pathlib import Path
import sys

path = Path(sys.argv[1])
lines = path.read_text().splitlines()
if 'CONTACT failures=0' not in lines or any('ERROR:' in line for line in lines):
    raise SystemExit('Missing pass marker or failed contact check')
records = {}
for prefix in ('COLD','FORWARD','CORNERS'):
    records[prefix] = [json.loads(line.partition(' ')[2]) for line in lines if line.startswith(prefix+' {')]
labels = [(b, bias) for b in (64,96,128) for bias in (False,True)]
speeds = [10,14.4,25,25.2,40,50,65,80,100]
rows = {(r['band'], r['bias'], r['speed']): r for r in records['FORWARD']}
if len(rows) != len(labels)*len(speeds):
    raise SystemExit('Incomplete speed sweep')
print('Counts are outside gate / loaded cast misses')
print('km/h | stop m | samples | ' + ' | '.join(f'{b} {"lead" if bias else "center"}' for b,bias in labels))
continuous = {key: 0 for key in labels}
for speed in speeds:
    counts = []
    for key in labels:
        row = rows[(*key,speed)]
        counts.append(f"{row['unready']}/{row['unsupported']}")
        if row['near']:
            raise SystemExit('Lost immediate support')
        if row['unready'] == row['unsupported'] == 0:
            continuous[key] = speed
    print(f"{speed} | {row['stop']:.2f} | {row['samples']} | " + ' | '.join(counts))
print('Highest complete sampled footprint (km/h) | ' + ' | '.join(map(str,continuous.values())))
path.with_suffix('.json').write_text(json.dumps(records,indent=2)+'\n')
