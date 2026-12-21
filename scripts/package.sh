#!/usr/bin/env bash
# Build a Rust object with the release profile. Only the object and public inputs ship.
set -euo pipefail
cd "$(dirname "$0")/.."
root=$PWD
revision=0c4e76ba4ce661ce98e9088b75951cc3a35b7a01
source_sha=ab16e0b46352e4592ddf71bd8b831bb0dee475acdaf1040c6aa5dcac7ed592b2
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
    ./frehm --help | grep -F 'Interactive first edit: frehm' >/dev/null
    ./frehm backends | grep '"ok": true' >/dev/null
    ./frehm demo --fast --output-dir "$work/demo" >/dev/null
    ./frehm validate "$work/demo/project.json" --check-assets
    ffprobe -v error -show_entries stream=codec_name -of csv=p=0 "$work/demo/demo_final.mp4" > "$work/codecs"
    grep -Fx h264 "$work/codecs"
    grep -Fx aac "$work/codecs"
    ./frehm start "$work/demo/demo_final.mp4" --start 1 --duration 2 --text "First cut" --output-dir "$work/edit"
    ./frehm validate "$work/edit/project.json" --check-assets
    test -s "$work/edit/preview.png"
    test "$(ffprobe -v error -select_streams v:0 -show_entries stream=nb_frames -of csv=p=0 "$work/edit/final.mp4")" = 60
)
mv "$archive" "$root/dist/"
shasum -a 256 "$root/dist/$name.tar.gz"
