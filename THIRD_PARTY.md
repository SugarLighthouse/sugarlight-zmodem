# Third-party provenance

`vendor/lrzsz/` is the unmodified official lrzsz 0.13.1 release.

- Author: Uwe Ohse and contributors; original rzsz by Chuck Forsberg.
- Source: https://www.ohse.de/uwe/releases/lrzsz-0.13.1.tar.gz
- Homepage: https://www.ohse.de/uwe/software/lrzsz.html
- Archive SHA-256: `112f91059fbd118e016d800c1a5c5a1702e965d8b9bfbda6015e44e20bfb93c9`
- License: GNU GPL version 2 or later; see `vendor/lrzsz/COPYING`
  and individual file headers. Preserve all copyright and license notices.

Sugarlight build scripts change the generated config.h PACKAGE and VERSION
values in the build directory and rename the installed binaries. The protocol
implementation is upstream lrzsz, not a clean-room implementation. Distributed
source archives and SRPMs include the complete corresponding source and scripts.
Build toolchains (Alpine/musl/GCC) have their own licenses; musl's notice must
accompany static binary distributions (see packaging/musl-COPYRIGHT).

## Maintained build patches

`patches/0001-preserve-pending-terminal-output.patch` changes terminal cleanup
from TCIOFLUSH to TCIFLUSH. Discarding output can lose the final ZMODEM OO
bytes or cancellation bytes before the transport reads them, forcing farewell
retries. A regression test delays reading the sender's farewell until it exits.
The patch is applied only to the private build copy; vendor/lrzsz remains pristine.
