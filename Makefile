PREFIX ?= /usr/local
DESTDIR ?=
.PHONY: all test install clean dist rpm
all:
	./scripts/build.sh
test: all
	python3 tests/transfer.py --bin-dir build/bin
install: all
	install -d "$(DESTDIR)$(PREFIX)/bin"
	install -m 755 build/bin/slrz build/bin/slsz "$(DESTDIR)$(PREFIX)/bin/"
	ln -s slrz "$(DESTDIR)$(PREFIX)/bin/rz"
	ln -s slsz "$(DESTDIR)$(PREFIX)/bin/sz"
dist:
	./scripts/source-dist.sh
rpm:
	./scripts/package.sh
clean:
	rm -rf build dist
