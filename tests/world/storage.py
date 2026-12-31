"""Local SQLite sensitivity probe. Uses only new temporary files."""
import hashlib
import json
from pathlib import Path
import shutil
import sqlite3
import tempfile
import time


def digest(path):
    with path.open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').digest()


def measure(folder, count):
    work = folder / 'work.sqlite'
    saved = folder / 'slot.sqlite'
    db = sqlite3.connect(work)
    db.execute('PRAGMA synchronous=FULL')
    db.execute('CREATE TABLE changes(id INTEGER PRIMARY KEY, region INTEGER, value BLOB)')
    db.execute('CREATE INDEX spatial ON changes(region)')
    row = {'rows': count}
    start = time.perf_counter_ns()

    def mark(label):
        nonlocal start
        now = time.perf_counter_ns()
        row[label+'_ms'] = (now-start)/1e6
        start = now

    with db:
        db.executemany('INSERT INTO changes VALUES(?,?,zeroblob(1024))',
                       ((i, i//64) for i in range(count)))
    mark('insert')
    with db:
        db.execute("UPDATE changes SET value=randomblob(1024) WHERE id<100")
    db.close()
    mark('update100')
    shutil.copyfile(work, saved)
    mark('copy')
    checksum = digest(saved)
    mark('hash')
    work.unlink()
    assert digest(saved) == checksum
    shutil.copyfile(saved, work)
    mark('restore')
    db = sqlite3.connect(work)
    assert len(db.execute('SELECT * FROM changes WHERE region=1').fetchall()) == 64
    mark('region')
    size = sum(len(blob) for (blob,) in db.execute('SELECT value FROM changes'))
    assert size == count*1024
    db.close()
    mark('scan')
    row['bytes'] = saved.stat().st_size
    return row


if __name__ == '__main__':
    out = Path(__file__).resolve().parents[2] / 'benchmarks/world'
    out.mkdir(exist_ok=True, parents=True)
    (out.parent/'.gdignore').touch()
    with (out / 'storage.jsonl').open('w') as log:
        for rows in (1000, 10000, 100000):
            with tempfile.TemporaryDirectory(dir=out) as temp:
                result = json.dumps(measure(Path(temp), rows))
                print(result, file=log)
                print(result)
