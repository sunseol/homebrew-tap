#!/bin/sh
# Run from an extracted Frehm core directory. Use the host's FFmpeg headers and libraries.
set -eu
set -f
out=${1:?Pass the output path for the new frehm executable}
if [ -e "$out" ] || [ -L "$out" ]; then
    echo "Refusing to overwrite $out" >&2
    exit 1
fi
case "$(uname -s)-$(uname -m)" in
    Darwin-arm64) target=macos-arm64; set -- -framework Metal -framework Foundation -lobjc -Wl,-dead_strip,-x ;;
    Linux-x86_64) target=linux-x86_64; set -- -pthread -ldl -lm -lrt -lutil -Wl,--gc-sections,-s ;;
    Linux-aarch64) target=linux-arm64; set -- -pthread -ldl -lm -lrt -lutil -Wl,--gc-sections,-s ;;
    *) echo "Unsupported host. Use the Frehm source installer." >&2; exit 1 ;;
esac
if [ "$(cat TARGET)" != "$target" ]; then
    echo "Wrong Frehm core for $target" >&2
    exit 1
fi
flags=$(pkg-config --cflags --libs libavformat libavcodec libavutil libswscale libswresample)
# pkg-config outputs a list of compiler arguments for standard system or Homebrew prefixes.
# shellcheck disable=SC2086
"${CC:-cc}" -O3 -o "$out" libav_shim.c frehm.o $flags "$@"
