from __future__ import annotations

import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


ROOT = Path(__file__).resolve().parent
OUT = ROOT / "concepts-v3"
S = 3
SIZE = 1024

INK = "#202624"
INK_2 = "#2A3230"
IVORY = "#F5F0E6"
PAPER_2 = "#D8D2C3"
SAGE = "#7D8867"
CORAL = "#DF6255"
CORAL_DARK = "#B64D45"
SHADOW = "#111715"


def layered_field(color: str) -> Image.Image:
    image = Image.new("RGB", (SIZE, SIZE), color)
    # Deterministic fine grain keeps the matte surface from feeling synthetic.
    grain = Image.new("L", (SIZE, SIZE), 128)
    pixels = grain.load()
    rng = random.Random(20261215)
    for _ in range(18000):
        x = rng.randrange(SIZE)
        y = rng.randrange(SIZE)
        pixels[x, y] = 132 if rng.random() > 0.5 else 124
    grain = grain.resize((SIZE, SIZE), Image.Resampling.NEAREST)
    texture = Image.merge("RGB", (grain, grain, grain))
    return Image.blend(image, texture, 0.025)


def rounded_layer(
    width: int,
    height: int,
    radius: int,
    fill: str,
    rotate: float,
    extra=None,
) -> Image.Image:
    pad = 80
    layer = Image.new("RGBA", (width + pad * 2, height + pad * 2), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    draw.rounded_rectangle(
        (pad, pad, pad + width, pad + height),
        radius=radius,
        fill=fill,
    )
    if extra:
        extra(draw, pad)
    return layer.rotate(
        rotate,
        resample=Image.Resampling.BICUBIC,
        expand=True,
    )


def paste_center(base: Image.Image, layer: Image.Image, cx: int, cy: int) -> None:
    base.alpha_composite(layer, (round(cx - layer.width / 2), round(cy - layer.height / 2)))


def ink_stack() -> Image.Image:
    image = layered_field(INK).convert("RGBA")
    # Soft matte shadow.
    shadow = rounded_layer(450, 548, 72, SHADOW, -7)
    shadow.putalpha(shadow.getchannel("A").point(lambda a: round(a * 0.42)))
    paste_center(image, shadow, 526, 548)

    back = rounded_layer(452, 550, 72, SAGE, -8)
    paste_center(image, back, 512, 508)

    middle = rounded_layer(452, 550, 72, PAPER_2, 5)
    paste_center(image, middle, 512, 508)

    def front_extra(draw: ImageDraw.ImageDraw, pad: int) -> None:
        # Coral page tab is part of the front sheet, not a separate decoration.
        draw.rounded_rectangle(
            (pad + 330, pad - 42, pad + 402, pad + 184),
            radius=24,
            fill=CORAL,
        )
        # Seven debossed study marks; no text-like lines or chart marks.
        for index in range(7):
            x = pad + 88 + index * 46
            draw.ellipse(
                (x, pad + 448, x + 13, pad + 461),
                fill=INK if index < 6 else CORAL_DARK,
            )

    front = rounded_layer(448, 530, 72, IVORY, -3, front_extra)
    paste_center(image, front, 512, 520)
    return image.convert("RGB").resize((SIZE, SIZE), Image.Resampling.LANCZOS)


def ivory_fold() -> Image.Image:
    image = layered_field(IVORY).convert("RGBA")
    shadow = rounded_layer(468, 536, 74, "#CBC4B5", -5)
    shadow.putalpha(shadow.getchannel("A").point(lambda a: round(a * 0.62)))
    paste_center(image, shadow, 530, 536)

    def page_extra(draw: ImageDraw.ImageDraw, pad: int) -> None:
        draw.rounded_rectangle(
            (pad + 336, pad - 42, pad + 408, pad + 176),
            radius=24,
            fill=CORAL,
        )
        # Folded upper-right corner as a deep-pine cut.
        draw.polygon(
            [
                (pad + 468, pad),
                (pad + 468, pad + 132),
                (pad + 336, pad),
            ],
            fill=INK,
        )
        for index in range(7):
            x = pad + 92 + index * 46
            draw.ellipse(
                (x, pad + 450, x + 13, pad + 463),
                fill=INK if index < 6 else CORAL_DARK,
            )

    page = rounded_layer(468, 544, 74, INK, -4, page_extra)
    paste_center(image, page, 512, 520)
    return image.convert("RGB").resize((SIZE, SIZE), Image.Resampling.LANCZOS)


def coral_quire() -> Image.Image:
    image = layered_field(CORAL).convert("RGBA")
    # One quiet porch of paper; high contrast without dark teal.
    shadow = rounded_layer(454, 548, 78, CORAL_DARK, -4)
    shadow.putalpha(shadow.getchannel("A").point(lambda a: round(a * 0.56)))
    paste_center(image, shadow, 528, 540)

    def page_extra(draw: ImageDraw.ImageDraw, pad: int) -> None:
        # Dark bookmark channel.
        draw.rounded_rectangle(
            (pad + 330, pad - 44, pad + 404, pad + 184),
            radius=24,
            fill=INK,
        )
        draw.polygon(
            [
                (pad + 468, pad),
                (pad + 468, pad + 136),
                (pad + 332, pad),
            ],
            fill=INK,
        )
        for index in range(7):
            x = pad + 90 + index * 46
            draw.ellipse(
                (x, pad + 452, x + 13, pad + 465),
                fill=INK if index < 6 else SAGE,
            )

    page = rounded_layer(460, 548, 76, IVORY, 4, page_extra)
    paste_center(image, page, 512, 520)
    return image.convert("RGB").resize((SIZE, SIZE), Image.Resampling.LANCZOS)


def rounded_mask(size: int, radius: int) -> Image.Image:
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, size - 1, size - 1),
        radius=radius,
        fill=255,
    )
    return mask


def make_sheet(items: list[tuple[str, Image.Image]]) -> None:
    sheet = Image.new("RGB", (1500, 760), "#F7F4EE")
    draw = ImageDraw.Draw(sheet)
    title = ImageFont.truetype("C:/Windows/Fonts/msyhbd.ttc", 42)
    label = ImageFont.truetype("C:/Windows/Fonts/msyh.ttc", 24)
    small = ImageFont.truetype("C:/Windows/Fonts/msyh.ttc", 18)
    draw.text((72, 48), "进步笔记 · 第三代 App Icon 方向", fill=INK, font=title)
    draw.text(
        (74, 108),
        "三主色 / 叠页书签 / 去除通用勾线、书本插画和图表感",
        fill="#6B716C",
        font=label,
    )
    for index, (name, icon) in enumerate(items):
        x = 72 + index * 474
        big = icon.resize((326, 326), Image.Resampling.LANCZOS)
        sheet.paste(big, (x, 190), rounded_mask(326, 80))
        draw.text((x, 540), name, fill=INK, font=label)
        tiny = icon.resize((58, 58), Image.Resampling.LANCZOS)
        sheet.paste(tiny, (x, 586), rounded_mask(58, 13))
        draw.text((x + 76, 602), "58px 小尺寸", fill="#6B716C", font=small)
    sheet.save(OUT / "concept-sheet.png")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    items = [
        ("A · Ink Stack / 墨叠笺", ink_stack()),
        ("B · Paper Fold / 纸面折笺", ivory_fold()),
        ("C · Coral Quire / 朱砂书签", coral_quire()),
    ]
    for letter, (_, icon) in zip("ABC", items):
        icon.save(OUT / f"concept-{letter}-1024.png")
    make_sheet(items)


if __name__ == "__main__":
    main()
