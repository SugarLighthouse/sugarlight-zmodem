%global debug_package %{nil}
%global _build_id_links none
Name:           sugarlight-zmodem
Version:        %{sl_version}
Release:        1
Summary:        Sugarlight ZMODEM file transfer with rz and sz compatibility
License:        GPL-2.0-or-later AND MIT
Source0:        %{name}-%{version}.tar.gz
ExclusiveArch:  x86_64 aarch64
# Statically linked musl binaries; no shell scriptlets or runtime libraries.
AutoReqProv:    no
Conflicts:      lrzsz
Provides:       rz
Provides:       sz

%description
Sugarlight's maintained lrzsz-based ZMODEM distribution. slrz and slsz are
native executables; rz and sz are relative symlinks for terminal clients.

%prep
%setup -q

%build
CFLAGS="-Os" LDFLAGS="-static" ./scripts/build.sh
strip build/bin/slrz build/bin/slsz

%install
mkdir -p %{buildroot}/usr/bin
install -m 755 build/bin/slrz build/bin/slsz %{buildroot}/usr/bin/
ln -s slrz %{buildroot}/usr/bin/rz
ln -s slsz %{buildroot}/usr/bin/sz

%check
python3 tests/transfer.py --bin-dir build/bin

%files
%license LICENSE packaging/musl-COPYRIGHT
%doc README.md THIRD_PARTY.md CHANGELOG.md
/usr/bin/slrz
/usr/bin/slsz
/usr/bin/rz
/usr/bin/sz
