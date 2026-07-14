from __future__ import annotations

from pathlib import Path
import math
import random

from PIL import Image, ImageDraw, ImageFilter


ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "Assets" / "RuinedSignal"
SCALE = 3


PALETTE = {
    "void": (7, 16, 13, 255),
    "deep": (16, 35, 30, 255),
    "stone": (34, 58, 49, 255),
    "moss": (54, 88, 70, 255),
    "signal": (102, 242, 172, 255),
    "signal_dim": (57, 154, 112, 255),
    "amber": (242, 179, 79, 255),
    "rust": (109, 47, 39, 255),
    "text": (235, 245, 237, 255),
}


def canvas(size: tuple[int, int], fill: tuple[int, int, int, int] = (0, 0, 0, 0)) -> Image.Image:
    return Image.new("RGBA", (size[0] * SCALE, size[1] * SCALE), fill)


def d(img: Image.Image) -> ImageDraw.ImageDraw:
    return ImageDraw.Draw(img)


def sxy(points):
    return [(int(x * SCALE), int(y * SCALE)) for x, y in points]


def sr(box):
    return tuple(int(v * SCALE) for v in box)


def save(img: Image.Image, rel: str) -> None:
    path = OUT / rel
    path.parent.mkdir(parents=True, exist_ok=True)
    if SCALE != 1:
        img = img.resize((img.width // SCALE, img.height // SCALE), Image.Resampling.LANCZOS)
    img.save(path)


def line(draw: ImageDraw.ImageDraw, points, fill, width=1):
    draw.line(sxy(points), fill=fill, width=max(1, width * SCALE), joint="curve")


def rect(draw: ImageDraw.ImageDraw, box, fill=None, outline=None, width=1, radius=0):
    box = sr(box)
    if radius > 0:
        draw.rounded_rectangle(box, radius=radius * SCALE, fill=fill, outline=outline, width=max(1, width * SCALE))
    else:
        draw.rectangle(box, fill=fill, outline=outline, width=max(1, width * SCALE))


def poly(draw: ImageDraw.ImageDraw, points, fill=None, outline=None):
    draw.polygon(sxy(points), fill=fill, outline=outline)


def add_noise(img: Image.Image, opacity: int = 22, seed: int = 9) -> Image.Image:
    rng = random.Random(seed)
    noise = Image.new("RGBA", img.size, (0, 0, 0, 0))
    pix = noise.load()
    for y in range(0, img.height, 2):
        for x in range(0, img.width, 2):
            v = rng.randint(0, opacity)
            pix[x, y] = (190, 235, 210, v)
    return Image.alpha_composite(img, noise.filter(ImageFilter.GaussianBlur(0.35 * SCALE)))


def glow_layer(size, shapes) -> Image.Image:
    glow = Image.new("RGBA", size, (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    for kind, data, color, width in shapes:
        if kind == "line":
            gd.line(sxy(data), fill=color, width=width * SCALE, joint="curve")
        elif kind == "rect":
            gd.rounded_rectangle(sr(data[0]), radius=data[1] * SCALE, outline=color, width=width * SCALE)
        elif kind == "ellipse":
            gd.ellipse(sr(data), fill=color)
    return glow.filter(ImageFilter.GaussianBlur(5 * SCALE))


def draw_ruin_background(size: tuple[int, int], title: bool) -> Image.Image:
    img = canvas(size, PALETTE["void"])
    draw = d(img)
    w, h = size
    for y in range(h * SCALE):
        t = y / max(1, h * SCALE - 1)
        r = int(7 + 18 * t)
        g = int(16 + 32 * t)
        b = int(13 + 25 * t)
        draw.line([(0, y), (w * SCALE, y)], fill=(r, g, b, 255))
    draw = d(img)
    base_y = h - (76 if title else 46)
    for i, x in enumerate(range(-80, w + 180, 135)):
        height = (150 + (i % 4) * 46) if title else (84 + (i % 3) * 25)
        rect(draw, (x, base_y - height, x + 70 + (i % 2) * 35, h + 12), PALETTE["deep"])
        rect(draw, (x + 9, base_y - height + 20, x + 22, base_y - height + 54), (15, 43, 35, 210))
        if i % 2 == 0:
            line(draw, [(x + 58, base_y - height), (x + 84, base_y - height - 44)], PALETTE["moss"], 3)
            line(draw, [(x + 84, base_y - height - 44), (x + 128, base_y - height - 50)], PALETTE["signal_dim"], 2)
    for i in range(14 if title else 8):
        y = 82 + i * (28 if title else 23)
        alpha = 38 if i % 3 == 0 else 22
        line(draw, [(0, y), (w, y + math.sin(i) * 16)], (*PALETTE["signal"][:3], alpha), 1)
    shapes = [
        ("ellipse", (w * 0.64 - 95, h * 0.27 - 95, w * 0.64 + 95, h * 0.27 + 95), (*PALETTE["signal"][:3], 54), 1),
        ("line", [(w * 0.64, h * 0.08), (w * 0.64, h * 0.46)], (*PALETTE["signal"][:3], 120), 3),
    ]
    img = Image.alpha_composite(img, glow_layer(img.size, shapes))
    draw = d(img)
    line(draw, [(w * 0.64, h * 0.08), (w * 0.64, h * 0.46)], PALETTE["signal"], 2)
    for r in [54, 86, 122]:
        draw.arc(sr((w * 0.64 - r, h * 0.27 - r, w * 0.64 + r, h * 0.27 + r)), 210, 330, fill=(*PALETTE["signal"][:3], 150), width=2 * SCALE)
    return add_noise(img, 18 if title else 12, 17 if title else 19)


def panel(size: tuple[int, int], variant: str) -> Image.Image:
    img = canvas(size)
    draw = d(img)
    w, h = size
    fill = (18, 34, 30, 226)
    border = PALETTE["signal"] if variant in ("button", "input") else PALETTE["moss"]
    rect(draw, (3, 5, w - 3, h - 5), fill, (*border[:3], 215), 2, 6)
    rect(draw, (9, 11, w - 9, h - 11), (24, 50, 42, 168), (*PALETTE["stone"][:3], 190), 1, 4)
    line(draw, [(16, h - 12), (w * 0.28, h - 12), (w * 0.35, h - 19)], (*PALETTE["amber"][:3], 210), 2)
    line(draw, [(w - 18, 13), (w - w * 0.24, 13), (w - w * 0.31, 20)], (*PALETTE["signal"][:3], 210), 2)
    if variant == "button":
        img = Image.alpha_composite(img, glow_layer(img.size, [("rect", ((4, 5, w - 4, h - 5), 6), (*PALETTE["signal"][:3], 70), 2)]))
    if variant == "row":
        line(draw, [(12, h / 2), (w - 12, h / 2)], (*PALETTE["signal"][:3], 62), 1)
    return img


def logo() -> Image.Image:
    img = canvas((256, 256))
    draw = d(img)
    img = Image.alpha_composite(img, glow_layer(img.size, [("ellipse", (38, 32, 218, 218), (*PALETTE["signal"][:3], 80), 1)]))
    draw = d(img)
    poly(draw, [(128, 24), (170, 112), (146, 214), (128, 176), (110, 214), (86, 112)], (*PALETTE["stone"][:3], 245), PALETTE["signal"])
    poly(draw, [(128, 45), (151, 115), (128, 158), (105, 115)], (*PALETTE["signal"][:3], 230))
    line(draw, [(64, 92), (33, 76), (29, 43)], PALETTE["amber"], 4)
    line(draw, [(192, 92), (223, 76), (227, 43)], PALETTE["amber"], 4)
    for r in [44, 69, 94]:
        draw.arc(sr((128 - r, 84 - r, 128 + r, 84 + r)), 205, 335, fill=(*PALETTE["signal"][:3], 150), width=2 * SCALE)
    return img


def ship(kind: str) -> Image.Image:
    img = canvas((160, 160))
    draw = d(img)
    if kind == "player":
        img = Image.alpha_composite(img, glow_layer(img.size, [("ellipse", (54, 24, 106, 135), (*PALETTE["signal"][:3], 74), 1)]))
        draw = d(img)
        poly(draw, [(80, 18), (114, 116), (80, 96), (46, 116)], (*PALETTE["stone"][:3], 255), PALETTE["signal"])
        poly(draw, [(80, 34), (96, 87), (80, 78), (64, 87)], (*PALETTE["signal"][:3], 235))
        line(draw, [(56, 122), (39, 145)], PALETTE["amber"], 4)
        line(draw, [(104, 122), (121, 145)], PALETTE["amber"], 4)
    elif kind == "boss":
        img = Image.alpha_composite(img, glow_layer(img.size, [("ellipse", (22, 22, 138, 138), (*PALETTE["rust"][:3], 95), 1)]))
        draw = d(img)
        poly(draw, [(80, 23), (138, 64), (123, 126), (80, 143), (37, 126), (22, 64)], (*PALETTE["rust"][:3], 255), PALETTE["amber"])
        rect(draw, (54, 52, 106, 108), (*PALETTE["deep"][:3], 245), PALETTE["signal"], 2, 5)
        line(draw, [(30, 72), (10, 52)], PALETTE["amber"], 4)
        line(draw, [(130, 72), (150, 52)], PALETTE["amber"], 4)
    else:
        img = Image.alpha_composite(img, glow_layer(img.size, [("ellipse", (42, 42, 118, 118), (*PALETTE["signal_dim"][:3], 74), 1)]))
        draw = d(img)
        poly(draw, [(80, 31), (124, 82), (96, 124), (80, 108), (64, 124), (36, 82)], (*PALETTE["moss"][:3], 255), PALETTE["signal"])
        rect(draw, (62, 62, 98, 91), (*PALETTE["deep"][:3], 245), (*PALETTE["amber"][:3], 230), 2, 4)
    return img


def bullet() -> Image.Image:
    img = canvas((96, 40))
    draw = d(img)
    img = Image.alpha_composite(img, glow_layer(img.size, [("ellipse", (8, 7, 88, 33), (*PALETTE["amber"][:3], 120), 1)]))
    draw = d(img)
    poly(draw, [(12, 20), (68, 9), (90, 20), (68, 31)], (*PALETTE["amber"][:3], 245), PALETTE["signal"])
    line(draw, [(19, 20), (68, 20)], PALETTE["signal"], 2)
    return img


def main() -> None:
    save(draw_ruin_background((1280, 720), True), "UI/title_background.png")
    save(draw_ruin_background((1280, 720), False), "UI/gameplay_background.png")
    save(logo(), "UI/logo_mark.png")
    save(panel((440, 88), "button"), "UI/button_shell.png")
    save(panel((420, 280), "panel"), "UI/panel_shell.png")
    save(panel((260, 48), "input"), "UI/input_shell.png")
    save(panel((360, 44), "row"), "UI/leaderboard_row.png")
    save(panel((360, 48), "row"), "UI/settings_row.png")
    save(panel((360, 80), "hud"), "UI/hud_score_frame.png")
    save(ship("player"), "Actors/player_ship.png")
    save(ship("enemy"), "Actors/enemy_drone.png")
    save(ship("boss"), "Actors/boss_drone.png")
    save(bullet(), "VFX/bullet.png")


if __name__ == "__main__":
    main()
