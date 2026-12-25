from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter


ROOT = Path(__file__).resolve().parent

PINE = "#202624"
PINE_DEEP = "#15201C"
INK = "#1B2220"
IVORY = "#F5F0E6"
PAPER_2 = "#D8D2C3"
SAGE = "#7D8867"
CORAL = "#DF6255"
CORAL_DARK = "#B64D45"
WHITE = "#FFFFFF"
SOFT_PAPER = "#F3EDDF"
HAIRLINE = "#E7DECE"
SHADOW = "#111715"


def color(hex_color: str, alpha: int = 255) -> tuple[int, int, int, int]:
    raw = hex_color.lstrip("#")
    return (int(raw[0:2], 16), int(raw[2:4], 16), int(raw[4:6], 16), alpha)


def draw_line(
    draw: ImageDraw.ImageDraw,
    points: list[tuple[float, float]],
    fill: str,
    width: float,
    scale: int,
) -> None:
    scaled = [(round(x * scale), round(y * scale)) for x, y in points]
    w = max(1, round(width * scale))
    draw.line(scaled, fill=fill, width=w, joint="curve")
    r = w / 2
    for x, y in scaled:
        draw.ellipse((x - r, y - r, x + r, y + r), fill=fill)


def rounded_card(
    width: int,
    height: int,
    radius: int,
    fill: str,
    angle: float,
    scale: int,
    extra=None,
) -> Image.Image:
    pad = 44
    layer = Image.new(
        "RGBA",
        ((width + pad * 2) * scale, (height + pad * 2) * scale),
        (0, 0, 0, 0),
    )
    draw = ImageDraw.Draw(layer)
    draw.rounded_rectangle(
        (
            pad * scale,
            pad * scale,
            (pad + width) * scale,
            (pad + height) * scale,
        ),
        radius=radius * scale,
        fill=fill,
    )
    if extra is not None:
        extra(draw, pad, scale, width, height)
    if angle:
        layer = layer.rotate(
            angle,
            resample=Image.Resampling.BICUBIC,
            expand=True,
        )
    return layer


def composite_center(
    base: Image.Image,
    layer: Image.Image,
    center_x: float,
    center_y: float,
) -> None:
    x = round(center_x - layer.width / 2)
    y = round(center_y - layer.height / 2)
    base.alpha_composite(layer, (x, y))


def paste_card(
    base: Image.Image,
    width: int,
    height: int,
    radius: int,
    fill: str,
    center_x: float,
    center_y: float,
    angle: float,
    scale: int,
    extra=None,
    shadow_alpha: int = 82,
    shadow_blur: float = 9.0,
    shadow_offset: tuple[float, float] = (0.0, 8.0),
) -> None:
    layer = rounded_card(width, height, radius, fill, angle, scale, extra)
    shadow_alpha_channel = layer.getchannel("A").point(
        lambda value: round(value * shadow_alpha / 255)
    )
    shadow = Image.new("RGBA", layer.size, color(SHADOW))
    shadow.putalpha(shadow_alpha_channel)
    shadow = shadow.filter(
        ImageFilter.GaussianBlur(radius=shadow_blur * scale)
    )
    composite_center(
        base,
        shadow,
        (center_x + shadow_offset[0]) * scale,
        (center_y + shadow_offset[1]) * scale,
    )
    composite_center(base, layer, center_x * scale, center_y * scale)


def paper_page_extra(
    *,
    bookmark: bool,
    face: bool,
    dots: bool,
    wink: bool = False,
):
    def extra(
        draw: ImageDraw.ImageDraw,
        pad: int,
        scale: int,
        width: int,
        height: int,
    ) -> None:
        if bookmark:
            bookmark_w = round(width * 0.165)
            bookmark_h = round(height * 0.39)
            x2 = pad + width - round(width * 0.13)
            draw.rounded_rectangle(
                (
                    (x2 - bookmark_w) * scale,
                    (pad - 16) * scale,
                    x2 * scale,
                    (pad + bookmark_h) * scale,
                ),
                radius=round(bookmark_w * 0.36) * scale,
                fill=CORAL,
            )

        if face:
            eye_y = pad + round(height * 0.42)
            left_x = pad + round(width * 0.36)
            right_x = pad + round(width * 0.64)
            eye_r = max(5, round(width * 0.031))
            draw.ellipse(
                (
                    (left_x - eye_r) * scale,
                    (eye_y - eye_r) * scale,
                    (left_x + eye_r) * scale,
                    (eye_y + eye_r) * scale,
                ),
                fill=INK,
            )
            if wink:
                draw_line(
                    draw,
                    [
                        (right_x - eye_r * 1.25, eye_y),
                        (right_x + eye_r * 1.25, eye_y),
                    ],
                    INK,
                    max(3.5, width * 0.018),
                    scale,
                )
            else:
                draw.ellipse(
                    (
                        (right_x - eye_r) * scale,
                        (eye_y - eye_r) * scale,
                        (right_x + eye_r) * scale,
                        (eye_y + eye_r) * scale,
                    ),
                    fill=INK,
                )

            x1 = pad + round(width * 0.32)
            x2 = pad + round(width * 0.68)
            y1 = eye_y + round(height * 0.02)
            y2 = eye_y + round(height * 0.25)
            stroke = max(5, round(width * 0.032))
            draw.arc(
                (x1 * scale, y1 * scale, x2 * scale, y2 * scale),
                start=20,
                end=160,
                fill=INK,
                width=stroke * scale,
            )
            for angle in (20, 160):
                radians = math.radians(angle)
                cx = (x1 + x2) / 2
                cy = (y1 + y2) / 2
                rx = (x2 - x1) / 2
                ry = (y2 - y1) / 2
                px = cx + rx * math.cos(radians)
                py = cy + ry * math.sin(radians)
                radius = stroke / 2
                draw.ellipse(
                    (
                        (px - radius) * scale,
                        (py - radius) * scale,
                        (px + radius) * scale,
                        (py + radius) * scale,
                    ),
                    fill=INK,
                )

        if dots:
            dot_r = max(2.6, width * 0.015)
            gap = width * 0.09
            start_x = pad + width * 0.235
            y = pad + height - round(height * 0.105)
            for index in range(7):
                x = start_x + index * gap
                dot_color = CORAL_DARK if index == 6 else INK
                draw.ellipse(
                    (
                        (x - dot_r) * scale,
                        (y - dot_r) * scale,
                        (x + dot_r) * scale,
                        (y + dot_r) * scale,
                    ),
                    fill=dot_color,
                )

    return extra


def notebook_page_extra(
    *,
    ribbon: bool,
    line_color: str = "#B8BDAA",
):
    def extra(
        draw: ImageDraw.ImageDraw,
        pad: int,
        scale: int,
        width: int,
        height: int,
    ) -> None:
        if ribbon:
            ribbon_w = round(width * 0.20)
            x2 = pad + width - round(width * 0.18)
            draw.rounded_rectangle(
                (
                    (x2 - ribbon_w) * scale,
                    (pad - 10) * scale,
                    x2 * scale,
                    (pad + round(height * 0.42)) * scale,
                ),
                radius=max(4, round(ribbon_w * 0.32)) * scale,
                fill=CORAL,
            )
        for ratio, width_ratio in ((0.46, 0.62), (0.58, 0.70), (0.70, 0.54)):
            y = pad + round(height * ratio)
            x1 = pad + round(width * 0.18)
            x2 = pad + round(width * (0.18 + width_ratio))
            draw_line(
                draw,
                [(x1, y), (x2, y)],
                line_color,
                max(2.5, width * 0.022),
                scale,
            )

    return extra


def make_avatar() -> Image.Image:
    width, height = 596, 574
    scale = 4
    canvas = Image.new(
        "RGBA",
        (width * scale, height * scale),
        (0, 0, 0, 0),
    )
    cx, cy = 298, 284

    shadow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    shadow_draw = ImageDraw.Draw(shadow)
    shadow_draw.ellipse(
        (
            (cx - 276) * scale,
            (cy - 270) * scale,
            (cx + 276) * scale,
            (cy + 286) * scale,
        ),
        fill=color(SHADOW, 108),
    )
    shadow = shadow.filter(ImageFilter.GaussianBlur(radius=9 * scale))
    canvas.alpha_composite(shadow)

    draw = ImageDraw.Draw(canvas)
    draw.ellipse(
        (
            (cx - 282) * scale,
            (cy - 282) * scale,
            (cx + 282) * scale,
            (cy + 282) * scale,
        ),
        fill=PINE,
    )
    draw.ellipse(
        (
            (cx - 266) * scale,
            (cy - 266) * scale,
            (cx + 266) * scale,
            (cy + 266) * scale,
        ),
        outline="#3A4944",
        width=round(2.2 * scale),
    )

    inside = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    paste_card(
        inside,
        320,
        334,
        64,
        SAGE,
        cx - 8,
        cy - 6,
        -8,
        scale,
        shadow_alpha=64,
        shadow_blur=8,
    )
    paste_card(
        inside,
        320,
        334,
        64,
        PAPER_2,
        cx + 9,
        cy,
        5,
        scale,
        shadow_alpha=76,
        shadow_blur=8,
    )
    paste_card(
        inside,
        306,
        324,
        60,
        IVORY,
        cx,
        cy,
        -2,
        scale,
        extra=paper_page_extra(bookmark=True, face=True, dots=True),
        shadow_alpha=86,
        shadow_blur=8,
    )

    mask = Image.new("L", canvas.size, 0)
    ImageDraw.Draw(mask).ellipse(
        (
            (cx - 282) * scale,
            (cy - 282) * scale,
            (cx + 282) * scale,
            (cy + 282) * scale,
        ),
        fill=255,
    )
    inside.putalpha(ImageChops.multiply(inside.getchannel("A"), mask))
    canvas.alpha_composite(inside)

    final = canvas.resize((width, height), Image.Resampling.LANCZOS)
    final.save(ROOT / "logo.png")
    return final


def make_welcome() -> Image.Image:
    width, height = 1242, 2208
    scale = 2
    art_width, art_height = 564, 443
    art = Image.new(
        "RGBA",
        (art_width * scale, art_height * scale),
        (0, 0, 0, 0),
    )

    halo = ImageDraw.Draw(art)
    halo.ellipse(
        (
            0,
            0,
            564 * scale - 1,
            443 * scale - 1,
        ),
        fill=SOFT_PAPER,
    )
    halo.ellipse(
        (
            14 * scale,
            14 * scale,
            550 * scale,
            429 * scale,
        ),
        outline=HAIRLINE,
        width=round(2 * scale),
    )

    ground = Image.new("RGBA", art.size, (0, 0, 0, 0))
    ground_draw = ImageDraw.Draw(ground)
    ground_draw.ellipse(
        (
            88 * scale,
            358 * scale,
            492 * scale,
            424 * scale,
        ),
        fill=color(SHADOW, 48),
    )
    ground = ground.filter(ImageFilter.GaussianBlur(radius=10 * scale))
    art.alpha_composite(ground)

    paste_card(
        art,
        158,
        216,
        44,
        SAGE,
        220,
        229,
        -8,
        scale,
        shadow_alpha=68,
        shadow_blur=9,
    )
    paste_card(
        art,
        160,
        220,
        44,
        PAPER_2,
        231,
        232,
        5,
        scale,
        shadow_alpha=76,
        shadow_blur=9,
    )
    paste_card(
        art,
        148,
        210,
        42,
        IVORY,
        222,
        234,
        -2,
        scale,
        extra=paper_page_extra(
            bookmark=True,
            face=True,
            dots=True,
            wink=True,
        ),
        shadow_alpha=86,
        shadow_blur=9,
    )

    paste_card(
        art,
        222,
        164,
        25,
        PINE,
        424,
        286,
        -5,
        scale,
        shadow_alpha=92,
        shadow_blur=10,
        shadow_offset=(0, 10),
    )
    paste_card(
        art,
        104,
        142,
        17,
        IVORY,
        397,
        267,
        -7,
        scale,
        extra=notebook_page_extra(ribbon=False),
        shadow_alpha=48,
        shadow_blur=6,
        shadow_offset=(0, 4),
    )
    paste_card(
        art,
        104,
        142,
        17,
        "#FBF8F0",
        449,
        260,
        7,
        scale,
        extra=notebook_page_extra(ribbon=True),
        shadow_alpha=48,
        shadow_blur=6,
        shadow_offset=(0, 4),
    )

    # Seven-day learning rhythm anchored at the base of the composition.
    rhythm = ImageDraw.Draw(art)
    dot_r = 3.4
    gap = 18
    start_x = 220
    dot_y = 411
    for index in range(7):
        x = start_x + index * gap
        dot_color = CORAL if index == 6 else INK
        rhythm.ellipse(
            (
                (x - dot_r) * scale,
                (dot_y - dot_r) * scale,
                (x + dot_r) * scale,
                (dot_y + dot_r) * scale,
            ),
            fill=dot_color,
        )

    art = art.resize((art_width, art_height), Image.Resampling.LANCZOS)
    page = Image.new("RGBA", (width, height), color(WHITE))
    page.alpha_composite(art, (324, 618))
    final = page.convert("RGB")
    final.save(ROOT / "welcome.png")
    return final


def main() -> None:
    make_avatar()
    make_welcome()
    print(ROOT / "logo.png")
    print(ROOT / "welcome.png")


if __name__ == "__main__":
    main()
