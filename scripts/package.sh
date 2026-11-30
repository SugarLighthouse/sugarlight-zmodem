#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"
VERSION=$(cat VERSION)
case $(uname -m) in
    x86_64) ARCH=x86_64 ;;
    aarch64|arm64) ARCH=aarch64 ;;
    *) echo 'Supported architectures: x86_64, aarch64' >&2; exit 1 ;;
esac
./scripts/source-dist.sh
TOP="$ROOT/build/rpmbuild-$ARCH"
mkdir -p "$TOP/SOURCES" "$TOP/SPECS" "$TOP/BUILD" "$TOP/RPMS" "$TOP/SRPMS"
cp "dist/sugarlight-zmodem-$VERSION.tar.gz" "$TOP/SOURCES/"
# gzip payload and SHA-256 digests support older RPM-based distributions.
rpmbuild -ba packaging/sugarlight-zmodem.spec --target "$ARCH" \
    --define "_topdir $TOP" --define "sl_version $VERSION" \
    --define '_binary_payload w9.gzdio' --define '_source_payload w9.gzdio' \
    --define '_binary_filedigest_algorithm 8' --define '_source_filedigest_algorithm 8'
cp "$TOP/RPMS/$ARCH/"*.rpm "$TOP/SRPMS/"*.rpm dist/
# Extract exactly the packaged payload for portable tarballs and testing.
PAYLOAD="$ROOT/build/payload-$ARCH"
mkdir -p "$PAYLOAD"
cd "$PAYLOAD"
rpm2cpio "$ROOT/dist/sugarlight-zmodem-$VERSION-1.$ARCH.rpm" | cpio -idm
for binary in usr/bin/slrz usr/bin/slsz; do
    if readelf -l "$binary" | grep -q INTERP; then
        echo "ERROR: $binary is dynamically linked" >&2; exit 1
    fi
done
python3 "$ROOT/tests/transfer.py" --bin-dir "$PAYLOAD/usr/bin"
tar -czf "$ROOT/dist/sugarlight-zmodem-$VERSION-linux-$ARCH.tar.gz" usr
cd "$ROOT/dist"
sha256sum ./*.rpm ./*.tar.gz > "SHA256SUMS-$ARCH"
