"""Produce one CSV line per completed graphical visit from lab.py JSONL exports."""
import csv
import json
from pathlib import Path
import sys


def summarize(rows, samples, result, ticks):
    begin, end = rows[0]['unix'], rows[-1]['unix']
    window = [s for s in samples if begin <= s['unix'] <= end]
    record = {k: result[k] for k in ('frames','fps','p50','p95','p99','max','over50','peak_jobs')}
    for key in ('p90','p999','consecutive25','windows','below59','longest_below59',
                'integration_p95_us','integration_max_us','main_p95_us'):
        record[key] = result.get(key)
    record.update(result['mean'])
    record.update(start_mib=rows[0]['rss_kib']/1024, end_mib=rows[-1]['rss_kib']/1024,
                  peak_mib=max(s['rss_kib'] for s in rows)/1024,
                  workers=max(r['workers']['general']['active_threads'] for r in rows),
                  runtime_pct=None, runqueue_pct=None, cpu_pct=None, main_pct=None, render_pct=None, temp_max_c=None)
    if len(window) >= 2:
        a, b = window[0], window[-1]
        span = b['time']-a['time']
        for key, label, unit in [('cpu_ticks','cpu_pct',ticks), ('main_ticks','main_pct',ticks),
                                 ('runtime_ns','runtime_pct',1e9), ('runqueue_ns','runqueue_pct',1e9),
                                 ('render_ns','render_pct',1e9)]:
            if a.get(key) is not None and b.get(key) is not None:
                record[label] = 100*(b[key]-a[key])/unit/span
        temps = [int(t)/1000 for sample in window for t in sample['package_mC'] if t]
        if temps:
            record['temp_max_c'] = max(temps)
    return {k: round(v,3) if isinstance(v,float) else v for k,v in record.items()}


def visits(path):
    samples, traces = [], []
    for line in path.read_text().splitlines():
        row = json.loads(line)
        if 'command' in row:
            ticks = row['clock_ticks']
        if 'cpu_ticks' in row and 'unix' in row:
            samples.append(row)
        if 'trace' in row:
            traces.append(row)
        if 'fps' in row:
            yield {'file':path.stem, **summarize(traces,samples,row,ticks)}
            traces.clear()


if __name__ == '__main__':
    writer = None
    for arg in sys.argv[1:]:
        for visit in visits(Path(arg)):
            if not writer:
                writer = csv.DictWriter(sys.stdout, fieldnames=list(visit))
                writer.writeheader()
            writer.writerow(visit)
