#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"
python3 - <<'PYCODE'
import gzip
import os
from pathlib import Path
import tarfile
import tempfile
version = Path('VERSION').read_text().strip()
name = 'sugarlight-zmodem-' + version
Path('dist').mkdir(exist_ok=True)
# Explicit allowlist, stable metadata/order, and atomic publication for multiarch builds.
roots = '''VERSION LICENSE Makefile README.md CHANGELOG.md CONTRIBUTING.md SECURITY.md
THIRD_PARTY.md vendor patches scripts packaging tests docs .github .gitignore .gitattributes .dockerignore'''.split()
paths = set()
for root in roots:
    path = Path(root)
    paths.add(path)
    if path.is_dir():
        paths.update(p for p in path.rglob('*') if '__pycache__' not in p.parts and p.suffix != '.pyc')
with tempfile.NamedTemporaryFile(dir='dist', delete=False) as output:
    temporary = output.name
    try:
        with gzip.GzipFile(filename='', fileobj=output, mode='wb', mtime=0) as compressed:
            with tarfile.open(fileobj=compressed, mode='w|', format=tarfile.PAX_FORMAT) as archive:
                for path in sorted(paths):
                    info = archive.gettarinfo(str(path), name + '/' + str(path))
                    info.uid = info.gid = 0
                    info.uname = info.gname = 'root'
                    info.mtime = 0
                    if info.isfile():
                        with path.open('rb') as source:
                            archive.addfile(info, source)
                    else:
                        archive.addfile(info)
        output.flush()
        os.chmod(temporary, 0o644)
        os.replace(temporary, 'dist/' + name + '.tar.gz')
    finally:
        if os.path.exists(temporary):
            os.unlink(temporary)
PYCODE
