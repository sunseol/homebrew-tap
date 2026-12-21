# Frehm Homebrew tap

Packaging for [Frehm](https://github.com/sunseol/frehm-cli), a local command-line video editor.

## Install

Start with Homebrew and the platform's C build tools.

```sh
brew install sunseol/tap/frehm
```

On Apple Silicon macOS and 64-bit Linux (x86_64 or ARM64), this installs FFmpeg and pkgconf as needed. Rust is not required. Type `frehm` in a terminal, drop in a local video and press Enter. Type a caption or leave it blank. The terminal prints the full path of your new MP4.

You can also supply the file and caption in one command.

```sh
frehm start "my video.mov" --text "Day one"
```

Open `frehm-edit/final.mp4` to watch the first five seconds or less. The folder also contains a still preview, the selected excerpt and an editable project. Use `--start 2 --duration 3` for a different excerpt. [More examples](https://github.com/sunseol/frehm-cli/blob/main/docs/frehm_quickstart_en.md#first-cut).

Use `brew upgrade sunseol/tap/frehm` to update or `brew uninstall sunseol/tap/frehm` to remove. If a previous user-local Frehm is earlier in PATH, run `type -a frehm` and follow the [original installer's removal instructions](https://github.com/sunseol/frehm-cli/blob/main/docs/frehm_quickstart_en.md#install).

The native core package contains a precompiled Rust object, the C media bridge source, a local link script, the source revision and license notices. The final executable is built locally against the FFmpeg installation on the user's computer. Each package is tested with a rendered H.264/AAC demo before release.

## Maintainers

Update the reviewed source commit and archive checksum in `scripts/package.sh` together. Run `bash scripts/package.sh` with the indicated Rust toolchain including rust-docs, a C compiler, FFmpeg development files, pkg-config and ffprobe. Verify the three CI runs on main and release only the tested archives. The formula and installer must pin their checksums.

Frehm is [source-available](LICENSE). Commercial use of videos you make with it is permitted. Third-party licenses apply separately.
