# Contributing

Use issues to report the terminal client/version, Linux distribution, CPU,
command, and a minimal reproduction. Do not attach sensitive transfer data.

Run `make test` for local development. Release validation runs on native
x86_64 and aarch64 Linux runners with static musl builds. `vendor/lrzsz` is
kept pristine: propose protocol patches separately and document provenance.
For an upstream upgrade, verify the archive, replace the vendor directory,
update THIRD_PARTY.md and version branding, then run both architecture jobs.

Submit pull requests with a description of behavior changes and validation.
See docs/RELEASING.md for release and compatibility gates.
