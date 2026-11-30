# Maintenance and releases

1. Review upstream security notes and CHANGELOG.md; update VERSION (SemVer).
2. Open a PR and require the `build` checks on both architectures. GitHub's
   standard ARM runner is intended for public repositories; private repositories
   may need a larger/self-hosted ARM runner and a workflow label adjustment.
3. Complete the manual client matrix in COMPATIBILITY.md before a stable release.
4. Push a matching tag, for example `v0.1.0`. CI refuses tags that differ from VERSION.
5. CI builds both RPMs, SRPM, full corresponding source archives, portable
   tarballs and checksums, then opens a **draft** GitHub Release. Review the
   artifacts, add compatibility/release notes, then publish the draft.
6. For production distribution, sign RPMs using an offline/restricted signing
   key, publish its fingerprint, and provide verification instructions. Initial
   build artifacts are unsigned; checksums detect corruption, not publisher identity.

No remote repository is configured in the source template. After creating an
empty GitHub repo under your account, use:

```sh
git remote add origin git@github.com:YOUR_ACCOUNT/sugarlight-zmodem.git
git push -u origin main
git tag v0.1.0
git push origin v0.1.0
```

Local multiarch builds (Docker Desktop includes emulation; a Linux host may
need separately configured binfmt/QEMU):

```sh
docker build --platform linux/amd64 -f packaging/Containerfile -t sugarlight-builder:amd64 .
docker run --rm --platform linux/amd64 -v "$PWD:/work" sugarlight-builder:amd64
docker build --platform linux/arm64 -f packaging/Containerfile -t sugarlight-builder:arm64 .
docker run --rm --platform linux/arm64 -v "$PWD:/work" sugarlight-builder:arm64
```

Builds always compile a fresh private source tree, including changed compiler flags. A local `make` build is native
and may be dynamically linked; distribute only the validated package outputs.

## Upstream update

Fetch only official release archives; verify against an independently published
signature/checksum when available (the initial recorded hash is locally computed).
Replace vendor/lrzsz with a clean extraction, update THIRD_PARTY.md and branding,
review licensing and protocol behavior, then rerun both native Linux jobs.
The source is vendored, so ordinary builds never download protocol code.

Pin/review build image and Actions versions before production releases. The
current Alpine minor tag tracks security patches and is not bit reproducible.
Protect main and release tags, enable private vulnerability reporting, and set
repository description/homepage to your actual Sugarlight domain.
