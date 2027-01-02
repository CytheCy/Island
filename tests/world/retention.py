"""Validate retention visits and print comparable settled and empty snapshots as CSV."""
import csv
import json
from pathlib import Path
import sys


def snapshots(path):
    rows = [json.loads(line) for line in path.read_text().splitlines()]
    config = rows[0]['config']
    if config['case'] != 'retention':
        raise ValueError('Expected a retention visit series')
    exits = [r for r in rows if 'exit_stats' in r]
    entries = [r for r in rows if 'cycle' in r]
    phases = [r for r in rows if 'residence' in r]
    count = config['cycles']
    if len(exits) != count or len(entries) != count or len(phases) != 2*count:
        raise ValueError('Incomplete retention series')
    for i, entry in enumerate(entries):
        native = exits[i]['exit_stats']
        if entry['cycle'] != i or any(native['tasks'].values()) or native['memory_pools']['voxel_used']:
            raise ValueError(f'Ordering or native drain failure on visit {i+1}')
        for offset, phase in enumerate(('settled', 'empty')):
            sample = phases[2*i+offset]
            if (sample['residence'], sample['phase']) != (i, phase):
                raise ValueError(f'Unexpected residence snapshot on visit {i+1}')
            yield dict(file=path.stem, visit=i+1, seed=entry['seed'], phase=phase,
                       **{k+'_MiB': round(v/1024, 3) for k, v in sample['kib'].items()},
                       static_MiB=round(sample['static']/1048576, 3),
                       **{k+'_MiB': round(sample['pool'][k]/1048576, 3)
                          for k in ('std_current', 'voxel_total', 'voxel_used')},
                       **{k: int(sample[k]) for k in ('nodes', 'objects', 'resources')})


if __name__ == '__main__':
    rows = list(snapshots(Path(sys.argv[1])))
    writer = csv.DictWriter(sys.stdout, fieldnames=list(rows[0]))
    writer.writeheader()
    writer.writerows(rows)
