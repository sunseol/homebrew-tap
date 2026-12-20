# Frehm Homebrew tap

Packaging for [Frehm](https://github.com/sunseol/frehm-cli), a local command-line video editor.

The native core package contains a precompiled Rust object, the C media bridge source, a local link script, the source revision and license notices. The final executable is built locally against the FFmpeg installation on the user's computer. Each package is tested with a rendered H.264/AAC demo before release.

## Maintainers

Update the reviewed source commit and archive checksum in `scripts/package.sh` together. Run `bash scripts/package.sh` with the indicated Rust toolchain including rust-docs, a C compiler, FFmpeg development files, pkg-config and ffprobe. Verify the three CI runs on main and release only the tested archives. The formula and installer must pin their checksums.

Frehm is [source-available](LICENSE). Commercial use of videos you make with it is permitted. Third-party licenses apply separately.
