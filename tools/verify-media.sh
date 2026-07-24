#!/usr/bin/env bash
set -euo pipefail
DIR="${1:-.}"
SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
MANIFEST="$SCRIPT_DIR/../MEDIA-SHA256.txt"
cd "$DIR"
sha256sum -c "$MANIFEST"
ffmpeg -v error -i night_of_the_lizard.h264 -f null -
python3 - <<'PY'
import os, struct
p='night_of_the_lizard.wav64'
with open(p,'rb') as f: h=f.read(28)
magic=h[:4]
version,fmt,ch,bits,freq,length,loop,start,state=struct.unpack('>BBBBIIIII', h[4:28])
assert magic == b'WV64'
assert (version,fmt,ch,bits,freq) == (6,0,1,16,32000)
assert start == 28 and state == 0
assert os.path.getsize(p) == start + length*ch*(bits//8)
print(f'WAV64 OK: {freq} Hz, {ch} ch, {length/freq:.3f} s')
PY
