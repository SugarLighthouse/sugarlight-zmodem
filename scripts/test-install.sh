#!/bin/sh
# Run only inside an expendable RPM-based test container.
set -eu
: "${SUGARLIGHT_TEST_CONTAINER:?Set only inside a disposable test container}"
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
VERSION=$(cat "$ROOT/VERSION")
ARCH=$(uname -m)
PACKAGE="$ROOT/dist/sugarlight-zmodem-$VERSION-1.$ARCH.rpm"
# Keep an independent distribution implementation for interoperability tests.
mkdir -p /tmp/sugarlight-reference
cp -L /usr/bin/rz /tmp/sugarlight-reference/rz
cp -L /usr/bin/sz /tmp/sugarlight-reference/sz
if rpm -ivh "$PACKAGE" > /tmp/sugarlight-conflict.log 2>&1; then
    echo 'ERROR: package did not conflict with lrzsz' >&2; exit 1
fi
grep -q 'conflicts' /tmp/sugarlight-conflict.log
rpm -e lrzsz
# Only RPM engine capabilities may remain as requirements.
REQUIRES=$(rpm -qp --requires "$PACKAGE" | sed '/^rpmlib(/d')
[ -z "$REQUIRES" ] || { echo "Unexpected runtime dependencies: $REQUIRES" >&2; exit 1; }
rpm -ivh "$PACKAGE"
rpm -V sugarlight-zmodem
python3 "$ROOT/tests/transfer.py" --bin-dir /usr/bin --reference-dir /tmp/sugarlight-reference
rpm -e sugarlight-zmodem
for path in /usr/bin/slrz /usr/bin/slsz /usr/bin/rz /usr/bin/sz; do
    [ ! -e "$path" ] && [ ! -L "$path" ] || exit 1
done
