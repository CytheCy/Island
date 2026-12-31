"""Compare v5 output metrics to the committed v4 survey by seed."""
from pathlib import Path
import csv
import json
import statistics

old = {int(row['seed']): row for row in csv.DictReader(open('docs/character/survey.csv'))}
results = {}
for path in Path('benchmarks/rocks').glob('survey-*.log'):
    for line in path.read_text().splitlines():
        if not line.startswith('MATCH '):
            continue
        r = json.loads(line[6:])
        key = r['seed']
        assert key not in results and r['invalid'] == 0
        results[key] = r
        if key in old:
            for col in ('area', 'main', 'summit', 'harbors', 'screened', 'farm_ha', 'margin',
                        'water_m2', 'ascent', 'lakes', 'gaps', 'rises', 'route_class', 'watersheds'):
                assert abs(float(old[key][col]) - float(r[col])) < .001, (key, col, old[key][col], r[col])
assert set(results) == set(old) | set(range(970800, 970808))
for group in ('default', 'held', 'extreme', 'new'):
    batch = [row for row in results.values() if row['group'] == group]
    print(group, len(batch))
    for col in ('area', 'main', 'summit', 'harbors', 'screened', 'farm_ha', 'ascent',
                'water_m2', 'margin', 'gaps', 'rises', 'invalid', 'route_class'):
        values = [r[col]/r['area'] if col=='main' else r[col] for r in batch]
        print(col, min(values), round(statistics.mean(values), 5), max(values))
