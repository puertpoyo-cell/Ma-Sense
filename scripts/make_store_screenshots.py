#!/usr/bin/env python3
"""App Store 스크린샷 합성 — 시뮬레이터 캡처 위에 캡션을 얹어 6.9인치 규격(1320x2868)으로 만든다.

screenshots.yml이 찍은 shots-store/<route>.png(마선생 팝업 끔)를 읽어 store/<순서>-<route>.png를 쓴다.
캡션은 docs/APP_STORE.md 2절 표와 같게 둔다 (바꿀 때 두 곳을 함께). 느낌표·이모지·약물명·감량 수치 없음.

사용: python3 scripts/make_store_screenshots.py <shots 폴더> <출력 폴더> [글꼴 경로]
Pillow가 필요하다 (CI 도구용, 앱 의존성 아님).
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

# 순서, 화면(-route), 캡션. docs/APP_STORE.md 2절
SHOTS = [
    ("today", "다음 투약까지, 한눈에"),
    ("sheet.dose", "어느 부위에 맞았는지 기록"),
    ("sheet.condition", "투약 후 24·48시간 컨디션"),
    ("history.dose", "빠진 기록도 나중에 채우기"),
    ("report", "진료 전 리포트 한 장"),
    ("sheet.protein", "단백질과 근력운동도 함께"),
]

W, H = 1320, 2868  # 6.9인치 세로
MIDNIGHT = (11, 18, 32)  # #0B1220
ACCENT = (127, 179, 255)  # #7FB3FF
INK = (242, 245, 250)  # #F2F5FA
BORDER = (255, 255, 255, 36)  # frostBorder white 0.14

# macOS 러너 기본 글꼴. 다른 환경에서는 세 번째 인자로 넘긴다
DEFAULT_FONTS = [
    ("/System/Library/Fonts/AppleSDGothicNeo.ttc", 6),  # Bold
    ("/usr/share/fonts/truetype/wqy/wqy-zenhei.ttc", 0),
]


def load_font(size, override=None):
    candidates = [(override, 0)] if override else DEFAULT_FONTS
    for path, index in candidates:
        if path and Path(path).exists():
            try:
                return ImageFont.truetype(path, size, index=index)
            except OSError:
                return ImageFont.truetype(path, size)
    raise SystemExit("한국어 글꼴을 찾지 못했습니다. 세 번째 인자로 글꼴 경로를 넘기세요")


def background():
    """midnight 바탕 + 좌상단 accent 6% 방사형 빛 (DESIGN_SYSTEM midnight 규칙과 같게)."""
    img = Image.new("RGB", (W, H), MIDNIGHT)
    glow = Image.new("L", (W, H), 0)
    d = ImageDraw.Draw(glow)
    r = int(W * 1.1)
    steps = 60
    for i in range(steps):
        rr = int(r * (1 - i / steps))
        d.ellipse((-rr, -rr, rr, rr), fill=int(255 * 0.06 * (i + 1) / steps * 2))
    tint = Image.new("RGB", (W, H), ACCENT)
    return Image.composite(tint, img, glow)


def compose(shot_path, caption, font):
    img = background()
    draw = ImageDraw.Draw(img, "RGBA")

    # 캡션: 위쪽 가운데
    cap_top = 190
    bbox = draw.textbbox((0, 0), caption, font=font)
    tw = bbox[2] - bbox[0]
    draw.text(((W - tw) / 2 - bbox[0], cap_top - bbox[1]), caption, font=font, fill=INK)

    # 화면: 캡션 아래, 둥근 모서리 + 1px 테두리 느낌의 얇은 선
    shot = Image.open(shot_path).convert("RGB")
    top = cap_top + (bbox[3] - bbox[1]) + 130
    max_h = H - top - 120
    scale = min((W - 200) / shot.width, max_h / shot.height)
    sw, sh = int(shot.width * scale), int(shot.height * scale)
    shot = shot.resize((sw, sh), Image.LANCZOS)
    radius = max(48, int(sw * 0.085))
    mask = Image.new("L", (sw, sh), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, sw - 1, sh - 1), radius=radius, fill=255)
    x = (W - sw) // 2
    img.paste(shot, (x, top), mask)
    draw.rounded_rectangle((x - 3, top - 3, x + sw + 2, top + sh + 2), radius=radius + 3,
                           outline=BORDER, width=4)
    return img


def main():
    if len(sys.argv) < 3:
        raise SystemExit(__doc__)
    src, out = Path(sys.argv[1]), Path(sys.argv[2])
    font = load_font(92, sys.argv[3] if len(sys.argv) > 3 else None)
    out.mkdir(parents=True, exist_ok=True)
    missing = []
    for n, (route, caption) in enumerate(SHOTS, start=1):
        path = src / f"{route}.png"
        if not path.exists():
            missing.append(route)
            continue
        target = out / f"{n:02d}-{route}.png"
        compose(path, caption, font).save(target, optimize=True)
        print(f"wrote {target}")
    if missing:
        raise SystemExit(f"캡처가 없는 화면: {', '.join(missing)}")


if __name__ == "__main__":
    main()
