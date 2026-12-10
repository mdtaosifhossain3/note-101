"""Draws the Notice 101 launcher icon sources (run: python3 tool/generate_app_icon.py).

Outputs, all 1024 px, into assets/icon/:
  app_icon.png             full-bleed icon (legacy launchers, store listing)
  app_icon_foreground.png  adaptive-icon foreground, kept inside the 66 dp safe zone
  app_icon_monochrome.png  Android 13+ themed-icon silhouette

The motif is the app's own unread notice card: a white card with the cyan
unread stripe, a title line, two body lines and the red "new" dot.
"""
from pathlib import Path
from PIL import Image, ImageDraw

CYAN = (8, 145, 178)        # #0891B2 brand
CYAN_DEEP = (14, 116, 144)  # stripe on white
INK = (15, 37, 48)          # #0F2530
MIST = (168, 208, 220)      # muted body lines
ALERT = (229, 72, 77)       # #E5484D
WHITE = (255, 255, 255)

SIZE, SS = 1024, 4          # draw 4x larger, then downsample for smooth edges
OUT = Path(__file__).resolve().parent.parent / 'assets' / 'icon'


def _card(draw, s, mono=False):
    """Draws the card centred on a 1024 canvas, scaled by the supersample s."""
    c = SIZE * s / 2
    w, h, r = 190 * s, 236 * s, 44 * s            # corners stay inside the safe zone
    card = WHITE
    hole = (0, 0, 0, 0) if mono else None
    draw.rounded_rectangle((c - w, c - h, c + w, c + h), r, fill=card)
    # Unread stripe on the leading edge.
    stripe = hole if mono else CYAN_DEEP
    draw.rounded_rectangle((c - w + 44 * s, c - h + 70 * s, c - w + 72 * s, c + h - 70 * s),
                           14 * s, fill=stripe)
    # Title line and two body lines.
    x0 = c - w + 108 * s
    lines = [(x0, c - 118 * s, c + 120 * s, 30, INK),
             (x0, c - 20 * s, c + 136 * s, 22, MIST),
             (x0, c + 52 * s, c + 70 * s, 22, MIST)]
    for x, y, x1, t, col in lines:
        fill = hole if mono else col
        draw.rounded_rectangle((x, y, x1, y + t * s), t * s / 2, fill=fill)
    # "New" dot on the top-right corner, ringed so it reads on any background.
    dx, dy, dr = c + w - 18 * s, c - h + 18 * s, 62 * s
    ring = 16 * s
    if mono:
        draw.ellipse((dx - dr - ring, dy - dr - ring, dx + dr + ring, dy + dr + ring), fill=(0, 0, 0, 0))
        draw.ellipse((dx - dr, dy - dr, dx + dr, dy + dr), fill=WHITE)
    else:
        draw.ellipse((dx - dr - ring, dy - dr - ring, dx + dr + ring, dy + dr + ring), fill=CYAN)
        draw.ellipse((dx - dr, dy - dr, dx + dr, dy + dr), fill=ALERT)


def _render(background, mono=False):
    big = Image.new('RGBA', (SIZE * SS, SIZE * SS), background)
    _card(ImageDraw.Draw(big), SS, mono)
    return big.resize((SIZE, SIZE), Image.LANCZOS)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    # Adaptive launchers show only the centre 72 of 108 dp; crop the same
    # way so the legacy/full-bleed icon shows the card at the same size.
    keep = round(SIZE * 72 / 108)
    edge = (SIZE - keep) // 2
    full = _render(CYAN + (255,)).crop((edge, edge, edge + keep, edge + keep))
    full.resize((SIZE, SIZE), Image.LANCZOS).save(OUT / 'app_icon.png')
    fg = _render((0, 0, 0, 0))
    # On the transparent foreground the dot's ring must match the adaptive
    # background colour, which it does (both CYAN).
    fg.save(OUT / 'app_icon_foreground.png')
    _render((0, 0, 0, 0), mono=True).save(OUT / 'app_icon_monochrome.png')
    print('wrote', *sorted(p.name for p in OUT.glob('*.png')))


if __name__ == '__main__':
    main()
