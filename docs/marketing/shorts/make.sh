#!/usr/bin/env bash
# 숏폼 클립 만들기. docs/marketing/SHORTS.md
# 사용: bash docs/marketing/shorts/make.sh <스토어 스크린샷 폴더(01-today.png ... watch/)> <출력 폴더>
# 필요: node + playwright, python3 + Pillow, ffmpeg. 글꼴(Noto Sans KR)은 fonts.googleapis.com에서 받는다
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; REPO="$(cd "$HERE/../../.." && pwd)"
SHOTS="$(cd "$1" && pwd)"; OUT="$(mkdir -p "$2" && cd "$2" && pwd)"
W="$(mktemp -d)"; cp "$HERE"/{clip.html,clips.js,render.js} "$W/"
mkdir -p "$W/fonts" "$W/img"
curl -s "https://fonts.googleapis.com/css2?family=Noto+Sans+KR:wght@400;500;700&display=block" -A "Mozilla/5.0 Chrome/120" > "$W/fonts/orig.css"
grep -o 'https://[^)]*' "$W/fonts/orig.css" | sort -u | (cd "$W/fonts" && xargs -P 16 -n 1 curl -s -O)
sed 's#https://fonts.gstatic.com/s/notosanskr/v[0-9]*/##g' "$W/fonts/orig.css" > "$W/fonts/noto.css"
python3 - "$SHOTS" "$W/img" <<'P'
import sys, glob, os
from PIL import Image
src, dst = sys.argv[1], sys.argv[2]
for f in glob.glob(src + '/*.png'):  # 스토어 스크린샷(1320x2868)에서 폰 부분만
    Image.open(f).convert('RGB').crop((118, 400, 1202, 2746)).save(os.path.join(dst, os.path.basename(f)))
for f in glob.glob(src + '/watch/*.png'):
    Image.open(f).convert('RGB').save(os.path.join(dst, os.path.basename(f)))
P
cp "$REPO/docs/privacy/app/img/icon.png" "$REPO"/docs/design/coach/*.svg "$W/img/"
mkdir -p "$OUT"
for c in launch clinic privacy; do node "$W/render.js" "$c" "$OUT/$c.mp4"; done
for c in launch clinic site privacy; do node "$W/render.js" "$c:after" "$OUT/$c-after.mp4"; done
echo "made clips in $OUT"
