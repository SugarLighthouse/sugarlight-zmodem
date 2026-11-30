# Compatibility matrix

Automated validation checks PTY ZMODEM transfers (binary, empty, Unicode/space
names, batch, overwrite policy), both invocation names, static ELF linkage,
RPM dependencies, install/uninstall, and interop with a distribution lrzsz.

Manual terminal-client tests are pending. Do not mark a client supported until
both directions, drag-and-drop, cancellation, and a large-file hash check pass.

| Client | Version | Upload | Download | Drag | Status |
| --- | --- | --- | --- | --- | --- |
| Xshell | — | — | — | — | Pending |
| SecureCRT | — | — | — | — | Pending |
| MobaXterm | — | — | — | — | Pending |
| iTerm2 + ZMODEM integration | — | — | — | — | Pending |

A terminal must implement ZMODEM. PTY tests exercise the protocol stream;
they cannot certify the client's GUI behavior. Test jump hosts and terminal
multiplexers separately. ZMODEM has legacy size limits; files near/above 4 GiB
must be validated explicitly before promising large-file support.
