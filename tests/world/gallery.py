"""Verify paired lab captures and report matched ABBA median frame intervals."""
import json
from pathlib import Path
import statistics
import sys

from PIL import Image, ImageChops, ImageStat

source = Path(sys.argv[1])
samples = {}
for line in source.read_text().splitlines():
    row = json.loads(line)
    if 'omit' in row:
        samples.setdefault(row['site'], []).append(row)
if len(samples) != 13:
    sys.exit('Expected a complete gallery')
for site, group in samples.items():
    assert [g['omit'] for g in group] == ['control','full','repeat','control_repeat']
    assert len({g['primitives'] for g in group}) == 1, site
    before, after = [statistics.mean(g['median'] for g in group if g['omit'].startswith('control') == old)
                     for old in (True,False)]
    a, b = [Image.open(source.with_name(f'{source.stem}-{mode}-{site}.png')).convert('RGB')
            for mode in ('control','full')]
    assert a.size == b.size
    diff = ImageChops.difference(a,b)
    mean = statistics.mean(ImageStat.Stat(diff).mean)
    print(f'{site:12} {before:.3f} -> {after:.3f} ms   {100*(after/before-1):+.1f}%   RGB MAE {mean:.5f}')
