#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
VERSION=$(cat "$ROOT/VERSION")
BUILD=${BUILD_DIR:-"$ROOT/build"}
mkdir -p "$BUILD"
BUILD=$(CDPATH= cd -- "$BUILD" && pwd)
# Always rebuild a private source copy, so vendor edits and compiler flags
# cannot silently reuse stale objects from another platform/toolchain.
[ "$BUILD" != / ] && [ "$BUILD" != "$ROOT" ] || exit 1
rm -rf "$BUILD/source"
mkdir -p "$BUILD/source"
cp -Rp "$ROOT/vendor/lrzsz/." "$BUILD/source/"
cd "$BUILD/source"
for patchfile in "$ROOT"/patches/*.patch; do
    patch -p1 < "$patchfile"
done
# Generated release files are included. Normalize their timestamp ordering
# after a Git checkout, avoiding an unexpected build-time autotools dependency.
touch aclocal.m4 configure config.h.in
find . -name Makefile.in -exec touch {} +
./configure --disable-nls --disable-Werror --enable-std=c99 --prefix=/usr
# Override only public branding, retaining upstream sources and attribution.
python3 - "$VERSION" <<'PYCODE'
import pathlib, re, sys
p = pathlib.Path('config.h')
s = p.read_text()
for name, value in {'PACKAGE': 'sugarlight-zmodem', 'VERSION': sys.argv[1] + ' (lrzsz 0.13.1)'}.items():
    s = re.sub(r'^#define ' + name + r' ".*"$', '#define ' + name + ' "' + value + '"', s, flags=re.M)
if p.read_text() != s:
    p.write_text(s)
PYCODE
make -C src -j"${JOBS:-2}" lrz lsz
mkdir -p "$BUILD/bin"
cp src/lrz "$BUILD/bin/slrz"
cp src/lsz "$BUILD/bin/slsz"
ln -sf slrz "$BUILD/bin/rz"
ln -sf slsz "$BUILD/bin/sz"
"$BUILD/bin/slrz" --version
"$BUILD/bin/slsz" --version
