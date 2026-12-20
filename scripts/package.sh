#!/usr/bin/env bash
# Build a Rust object with the release profile. Only the object and public inputs ship.
set -euo pipefail
cd "$(dirname "$0")/.."
root=$PWD
revision=663ae1b2ee3d59cc64de0b658e5c524691d3e887
source_sha=bd15c831d7321a916e2f13bb38b700dd942067c7131e04d2b34858d25363080c
export RUSTUP_TOOLCHAIN=1.92.0
case "$(uname -s)-$(uname -m)" in
    Darwin-arm64) target=macos-arm64; export MACOSX_DEPLOYMENT_TARGET=12.0 ;;
    Linux-x86_64) target=linux-x86_64 ;;
    Linux-aarch64) target=linux-arm64 ;;
    *) echo 'Unsupported build host' >&2; exit 1 ;;
esac
name="frehm-core-$target"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
src="$work/source"
core="$work/$name"
mkdir -p "$src" "$core" "$root/dist"
curl -qfsSL --proto '=https' --proto-redir '=https' --retry 2 \
    "https://codeload.github.com/sunseol/frehm-cli/tar.gz/$revision" -o "$work/src.tar.gz"
echo "$source_sha  $work/src.tar.gz" | shasum -a 256 -c -
tar -xzf "$work/src.tar.gz" --strip-components=1 -C "$src"
export CARGO_TARGET_DIR="$work/target"
unset CARGO_ENCODED_RUSTFLAGS
export RUSTFLAGS="--remap-path-prefix=$work=/build --remap-path-prefix=$HOME=/build-home"
(
    cd "$src/rust"
    cargo rustc --release --locked --offline -p frehm-cli --bin frehm -- --emit=obj
)
cp "$work"/target/release/deps/frehm-*.o "$core/frehm.o"
cp "$src/rust/crates/frehm-core/src/libav_shim.c" "$src/LICENSE" "$src/THIRD_PARTY_NOTICES.md" scripts/link.sh "$core/"
echo "$target" > "$core/TARGET"
echo "$revision" > "$core/REVISION"
rustc --version > "$core/RUST_VERSION"
rust_docs="$(rustc --print sysroot)/share/doc/rust"
cp "$rust_docs/COPYRIGHT-library.html" "$core/"
cp -R "$rust_docs/licenses" "$core/"
# Reject locally linked executables and any accidentally embedded build home.
file "$core/frehm.o" | grep -E 'Mach-O .*object|ELF .*relocatable'
nm -u "$core/frehm.o" > "$work/imports"
grep 'frehm_av_' "$work/imports" >/dev/null
if LC_ALL=C grep -aF -e "$HOME/" -e "$work/" "$core/frehm.o" >/dev/null; then
    echo 'Unexpected build path in object' >&2
    exit 1
fi
# Exercise the exact portable package in a fresh folder without Cargo.
export COPYFILE_DISABLE=1
archive="$work/$name.tar.gz"
tar -czf "$archive" -C "$work" "$name"
mkdir "$work/check"
tar -xzf "$archive" -C "$work/check"
(
    cd "$work/check/$name"
    sh link.sh ./frehm
    test "$(./frehm --version)" = "$("$CARGO_TARGET_DIR/release/frehm" --version)"
    ./frehm backends | grep '"ok": true' >/dev/null
    ./frehm demo --fast --output-dir "$work/demo" >/dev/null
    ./frehm validate "$work/demo/project.json" --check-assets
    ffprobe -v error -show_entries stream=codec_name -of csv=p=0 "$work/demo/demo_final.mp4" > "$work/codecs"
    grep -Fx h264 "$work/codecs"
    grep -Fx aac "$work/codecs"
)
mv "$archive" "$root/dist/"
shasum -a 256 "$root/dist/$name.tar.gz"
