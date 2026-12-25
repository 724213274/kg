from __future__ import annotations

import math
import random
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter


ROOT = Path(__file__).resolve().parent
OUT = ROOT / "fab"

SIZE = 512
S = 2
CANVAS = SIZE * S
UNIT = 8 * S
OFFSET = 64 * S
PAD = 28 * S

_GRADIENT_CACHE: dict[tuple[str, str, float], Image.Image] = {}


def rgba(value: str | tuple[int, int, int, int], alpha: int = 255):
    if isinstance(value, tuple):
        return value
    raw = value.lstrip("#")
    return (
        int(raw[0:2], 16),
        int(raw[2:4], 16),
        int(raw[4:6], 16),
        alpha,
    )


def lerp(a: float, b: float, t: float) -> int:
    return round(a + (b - a) * t)


def gradient(colors: tuple[str, str], angle: float = 90) -> Image.Image:
    key = (colors[0], colors[1], angle)
    cached = _GRADIENT_CACHE.get(key)
    if cached is not None:
        return cached

    c1 = rgba(colors[0])
    c2 = rgba(colors[1])
    radians = math.radians(angle)
    dx = math.cos(radians)
    dy = math.sin(radians)
    denom = abs(dx) + abs(dy)
    small = Image.new("RGB", (64, 64))
    pixels = small.load()
    for y in range(64):
        for x in range(64):
            t = ((x / 63 - 0.5) * dx + (y / 63 - 0.5) * dy) / denom + 0.5
            t = min(1.0, max(0.0, t))
            pixels[x, y] = (
                lerp(c1[0], c2[0], t),
                lerp(c1[1], c2[1], t),
                lerp(c1[2], c2[2], t),
            )
    _GRADIENT_CACHE[key] = small
    return small


def gradient_image(size: tuple[int, int], colors: tuple[str, str], angle: float = 90) -> Image.Image:
    small = gradient(colors, angle)
    return small.resize(size, Image.Resampling.BICUBIC)


def circle_mask(size: int = CANVAS) -> Image.Image:
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).ellipse((S, S, size - S - 1, size - S - 1), fill=255)
    return mask


def multiply_mask(overlay: Image.Image, mask: Image.Image) -> None:
    overlay.putalpha(ImageChops.multiply(overlay.getchannel("A"), mask))


def draw_background(canvas: Image.Image, cfg: dict, mask: Image.Image) -> None:
    style = cfg["style"]
    bg = gradient_image(
        (CANVAS, CANVAS),
        (cfg["bg1"], cfg["bg2"]),
        90 if style != "glass" else 120,
    )
    layer = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    layer.paste(bg, (0, 0), mask)
    canvas.alpha_composite(layer)

    if style in {"paper", "clay", "glass"}:
        glow = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
        draw = ImageDraw.Draw(glow)
        glow_color = cfg.get("glow", "#FFFFFF")
        alpha = {"paper": 42, "clay": 74, "glass": 105}[style]
        draw.ellipse(
            (CANVAS * 0.02, -CANVAS * 0.10, CANVAS * 0.78, CANVAS * 0.58),
            fill=rgba(glow_color, alpha),
        )
        blur = {"paper": 34, "clay": 42, "glass": 62}[style] * S
        glow = glow.filter(ImageFilter.GaussianBlur(blur))
        multiply_mask(glow, mask)
        canvas.alpha_composite(glow)

    if style == "glass":
        glow2 = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
        ImageDraw.Draw(glow2).ellipse(
            (CANVAS * 0.40, CANVAS * 0.46, CANVAS * 1.12, CANVAS * 1.10),
            fill=rgba(cfg.get("glow2", cfg.get("glow", "#FFFFFF")), 72),
        )
        glow2 = glow2.filter(ImageFilter.GaussianBlur(58 * S))
        multiply_mask(glow2, mask)
        canvas.alpha_composite(glow2)

    if style == "clay":
        shade = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
        ImageDraw.Draw(shade).ellipse(
            (-CANVAS * 0.18, CANVAS * 0.68, CANVAS * 1.18, CANVAS * 1.32),
            fill=rgba(cfg.get("shadow", "#000000"), 74),
        )
        shade = shade.filter(ImageFilter.GaussianBlur(46 * S))
        multiply_mask(shade, mask)
        canvas.alpha_composite(shade)

    rim = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    draw = ImageDraw.Draw(rim)
    if style == "editorial":
        inset = 4 * S
        draw.ellipse(
            (inset, inset, CANVAS - inset - 1, CANVAS - inset - 1),
            outline=rgba(cfg.get("border", cfg.get("ink", "#1B2220"))),
            width=round(4.5 * S),
        )
        dots = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
        dot_draw = ImageDraw.Draw(dots)
        step = 12 * S
        for row in range(11):
            for col in range(11):
                x = CANVAS * 0.63 + col * step + (row % 2) * step * 0.5
                y = CANVAS * 0.68 + row * step
                dot_draw.ellipse(
                    (x - 1.7 * S, y - 1.7 * S, x + 1.7 * S, y + 1.7 * S),
                    fill=rgba(cfg.get("border", cfg.get("ink", "#1B2220")), 48),
                )
        multiply_mask(dots, mask)
        canvas.alpha_composite(dots)
        canvas.alpha_composite(rim)
    elif style == "glass":
        inset = 2.4 * S
        draw.ellipse(
            (inset, inset, CANVAS - inset - 1, CANVAS - inset - 1),
            outline=(255, 255, 255, 92),
            width=round(1.7 * S),
        )
        draw.arc(
            (9 * S, 8 * S, CANVAS - 7 * S, CANVAS - 7 * S),
            start=198,
            end=318,
            fill=(255, 255, 255, 138),
            width=round(2.4 * S),
        )
        canvas.alpha_composite(rim)
    else:
        inset = 2.5 * S
        draw.ellipse(
            (inset, inset, CANVAS - inset - 1, CANVAS - inset - 1),
            outline=(255, 255, 255, 56 if style == "paper" else 84),
            width=round(1.4 * S),
        )
        canvas.alpha_composite(rim)

    if style in {"paper", "editorial"}:
        rng = random.Random(cfg["id"])
        grain = Image.new("L", (160, 160), 128)
        gp = grain.load()
        for _ in range(5200):
            x = rng.randrange(160)
            y = rng.randrange(160)
            gp[x, y] = 134 if rng.random() > 0.5 else 122
        grain = grain.resize((CANVAS, CANVAS), Image.Resampling.BILINEAR)
        texture = Image.merge("RGBA", (grain, grain, grain, Image.new("L", (CANVAS, CANVAS), 20)))
        multiply_mask(texture, mask)
        canvas.alpha_composite(texture)


def card_mask(
    width: int,
    height: int,
    radius: int,
    shape: str = "rounded",
    notch: int = 0,
) -> Image.Image:
    mask = Image.new("L", (width + PAD * 2, height + PAD * 2), 0)
    draw = ImageDraw.Draw(mask)
    draw.rounded_rectangle(
        (PAD, PAD, PAD + width, PAD + height),
        radius=radius,
        fill=255,
    )
    if shape == "bookmark":
        draw.polygon(
            [
                (PAD, PAD + height),
                (PAD + width / 2, PAD + height - notch),
                (PAD + width, PAD + height),
            ],
            fill=0,
        )
    return mask


def rounded_line(
    draw: ImageDraw.ImageDraw,
    points: list[tuple[float, float]],
    fill,
    width: int,
) -> None:
    draw.line(points, fill=fill, width=width, joint="curve")
    radius = width / 2
    for x, y in points:
        draw.ellipse((x - radius, y - radius, x + radius, y + radius), fill=fill)


def draw_plus(
    target: Image.Image,
    cx: float,
    cy: float,
    arm: float,
    width: float,
    color: str,
    style: str,
    shadow_color: str,
) -> None:
    width_px = max(2, round(width))
    shadow_color_rgba = rgba(shadow_color)
    if style == "clay":
        shadow = Image.new("RGBA", target.size, (0, 0, 0, 0))
        sd = ImageDraw.Draw(shadow)
        offset_y = 2.3 * S
        rounded_line(
            sd,
            [(cx, cy - arm + offset_y), (cx, cy + arm + offset_y)],
            rgba(shadow_color, 88),
            width_px,
        )
        rounded_line(
            sd,
            [(cx - arm, cy + offset_y), (cx + arm, cy + offset_y)],
            rgba(shadow_color, 88),
            width_px,
        )
        shadow = shadow.filter(ImageFilter.GaussianBlur(2.1 * S))
        target.alpha_composite(shadow)
    elif style == "paper":
        shadow = Image.new("RGBA", target.size, (0, 0, 0, 0))
        sd = ImageDraw.Draw(shadow)
        offset_y = 1.1 * S
        rounded_line(
            sd,
            [(cx, cy - arm + offset_y), (cx, cy + arm + offset_y)],
            rgba(shadow_color, 54),
            width_px,
        )
        rounded_line(
            sd,
            [(cx - arm, cy + offset_y), (cx + arm, cy + offset_y)],
            rgba(shadow_color, 54),
            width_px,
        )
        shadow = shadow.filter(ImageFilter.GaussianBlur(1.2 * S))
        target.alpha_composite(shadow)
    elif style == "editorial":
        shadow = Image.new("RGBA", target.size, (0, 0, 0, 0))
        sd = ImageDraw.Draw(shadow)
        dx = 2.2 * S
        dy = 2.6 * S
        rounded_line(
            sd,
            [(cx + dx, cy - arm + dy), (cx + dx, cy + arm + dy)],
            rgba(shadow_color, 220),
            width_px,
        )
        rounded_line(
            sd,
            [(cx - arm + dx, cy + dy), (cx + arm + dx, cy + dy)],
            rgba(shadow_color, 220),
            width_px,
        )
        target.alpha_composite(shadow)
    elif style == "glass":
        glow = Image.new("RGBA", target.size, (0, 0, 0, 0))
        gd = ImageDraw.Draw(glow)
        c = rgba(color, 130)
        rounded_line(gd, [(cx, cy - arm), (cx, cy + arm)], c, width_px)
        rounded_line(gd, [(cx - arm, cy), (cx + arm, cy)], c, width_px)
        glow = glow.filter(ImageFilter.GaussianBlur(5.5 * S))
        target.alpha_composite(glow)

    overlay = Image.new("RGBA", target.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    rounded_line(draw, [(cx, cy - arm), (cx, cy + arm)], rgba(color), width_px)
    rounded_line(draw, [(cx - arm, cy), (cx + arm, cy)], rgba(color), width_px)
    target.alpha_composite(overlay)


def card_layer(
    w_u: float,
    h_u: float,
    r_u: float,
    angle: float,
    colors: tuple[str, str],
    cfg: dict,
    decor=None,
    fill_alpha: int = 255,
    shape: str = "rounded",
    notch_u: float = 0,
    outline: str | None = None,
) -> Image.Image:
    width = round(w_u * UNIT)
    height = round(h_u * UNIT)
    radius = round(r_u * UNIT)
    notch = round(notch_u * UNIT)
    mask = card_mask(width, height, radius, shape=shape, notch=notch)
    grad = gradient_image(mask.size, colors, 90)
    effective_mask = mask
    if fill_alpha < 255:
        effective_mask = mask.point(lambda a: round(a * fill_alpha / 255))
    layer = Image.new("RGBA", mask.size, (0, 0, 0, 0))
    layer.paste(grad, (0, 0), effective_mask)

    style = cfg["style"]
    if style in {"paper", "clay", "glass"}:
        highlight = Image.new("RGBA", mask.size, (0, 0, 0, 0))
        hd = ImageDraw.Draw(highlight)
        alpha = {"paper": 32, "clay": 72, "glass": 48}[style]
        hd.ellipse(
            (
                PAD + width * 0.08,
                PAD + height * 0.02,
                PAD + width * 0.74,
                PAD + height * 0.46,
            ),
            fill=(255, 255, 255, alpha),
        )
        blur = {"paper": 9, "clay": 12, "glass": 14}[style] * S
        highlight = highlight.filter(ImageFilter.GaussianBlur(blur))
        multiply_mask(highlight, effective_mask)
        layer.alpha_composite(highlight)

    if outline:
        border = Image.new("RGBA", mask.size, (0, 0, 0, 0))
        bd = ImageDraw.Draw(border)
        bd.rounded_rectangle(
            (PAD, PAD, PAD + width, PAD + height),
            radius=radius,
            outline=rgba(outline),
            width=round(1.5 * S),
        )
        layer.alpha_composite(border)

    if style == "glass":
        edge = Image.new("RGBA", mask.size, (0, 0, 0, 0))
        ed = ImageDraw.Draw(edge)
        ed.rounded_rectangle(
            (PAD + 1.2 * S, PAD + 1.2 * S, PAD + width - 1.2 * S, PAD + height - 1.2 * S),
            radius=max(2, radius - round(1.2 * S)),
            outline=(255, 255, 255, 88),
            width=max(1, round(1.15 * S)),
        )
        layer.alpha_composite(edge)

    if decor is not None:
        decor(layer, mask, PAD, w_u, h_u, cfg)

    if angle:
        layer = layer.rotate(angle, resample=Image.Resampling.BICUBIC, expand=True)
    return layer


def composite_shape(
    canvas: Image.Image,
    layer: Image.Image,
    cx_u: float,
    cy_u: float,
    cfg: dict,
) -> None:
    style = cfg["style"]
    shadow_color = cfg.get("shadow", "#101512")
    settings = {
        "paper": (0, 6, 8, 66),
        "clay": (0, 10, 13, 92),
        "glass": (0, 8, 15, 58),
        "editorial": (6, 7, 0, 220),
    }
    sx, sy, blur, alpha = settings[style]
    alpha_channel = layer.getchannel("A").point(lambda v: round(v * alpha / 255))
    shadow = Image.new("RGBA", layer.size, rgba(shadow_color))
    shadow.putalpha(alpha_channel)
    if blur:
        shadow = shadow.filter(ImageFilter.GaussianBlur(radius=blur * S))
    center_x = OFFSET + cx_u * UNIT
    center_y = OFFSET + cy_u * UNIT
    canvas.alpha_composite(
        shadow,
        (
            round(center_x - layer.width / 2 + sx * S),
            round(center_y - layer.height / 2 + sy * S),
        ),
    )
    canvas.alpha_composite(
        layer,
        (round(center_x - layer.width / 2), round(center_y - layer.height / 2)),
    )


def local_xy(pad: int, x_u: float, y_u: float) -> tuple[float, float]:
    return pad + x_u * UNIT, pad + y_u * UNIT


def draw_tab(decor_layer, mask, pad, x_u, y_u, w_u, h_u, r_u, color, style, shadow_color):
    overlay = Image.new("RGBA", decor_layer.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    x1, y1 = local_xy(pad, x_u, y_u)
    x2, y2 = local_xy(pad, x_u + w_u, y_u + h_u)
    radius = round(r_u * UNIT)
    if style in {"clay", "editorial"}:
        sx = 1.8 * S if style == "editorial" else 0
        sy = 2.1 * S if style == "editorial" else 2.0 * S
        draw.rounded_rectangle(
            (x1 + sx, y1 + sy, x2 + sx, y2 + sy),
            radius=radius,
            fill=rgba(shadow_color, 210 if style == "editorial" else 72),
        )
        if style == "clay":
            overlay = overlay.filter(ImageFilter.GaussianBlur(1.6 * S))
            draw = ImageDraw.Draw(overlay)
    draw.rounded_rectangle((x1, y1, x2, y2), radius=radius, fill=rgba(color))
    if style in {"paper", "clay", "glass"}:
        highlight_h = max(1, round(1.35 * S))
        draw.rounded_rectangle(
            (
                x1 + 2.0 * S,
                y1 + 1.7 * S,
                x2 - 2.0 * S,
                y1 + 1.7 * S + highlight_h,
            ),
            radius=max(1, highlight_h),
            fill=(255, 255, 255, 36 if style == "paper" else 44),
        )
    decor_layer.alpha_composite(overlay)


def fold_decor(color: str):
    def decor(layer, mask, pad, w_u, h_u, cfg):
        overlay = Image.new("RGBA", layer.size, (0, 0, 0, 0))
        draw = ImageDraw.Draw(overlay)
        p1 = local_xy(pad, w_u - 9.0, 0)
        p2 = local_xy(pad, w_u, 0)
        p3 = local_xy(pad, w_u, 9.0)
        draw.polygon([p1, p2, p3], fill=rgba(color))
        multiply_mask(overlay, mask)
        layer.alpha_composite(overlay)

    return decor


def page_lines_decor(color: str, alpha: int = 150):
    def decor(layer, mask, pad, w_u, h_u, cfg):
        overlay = Image.new("RGBA", layer.size, (0, 0, 0, 0))
        draw = ImageDraw.Draw(overlay)
        for y_u, x2_u in ((11.0, 12.0), (15.0, 10.5)):
            x1, y = local_xy(pad, 4.2, y_u)
            x2, _ = local_xy(pad, x2_u, y_u)
            rounded_line(draw, [(x1, y), (x2, y)], rgba(color, alpha), round(1.4 * UNIT))
        multiply_mask(overlay, mask)
        layer.alpha_composite(overlay)

    return decor


def plus_decor(cx_u, cy_u, arm_u, width_u, color: str, style: str, shadow_color: str):
    def decor(layer, mask, pad, w_u, h_u, cfg):
        cx, cy = local_xy(pad, cx_u, cy_u)
        draw_plus(
            layer,
            cx,
            cy,
            arm_u * UNIT,
            max(2, width_u * UNIT),
            color,
            style,
            shadow_color,
        )

    return decor


def combined_decor(*decorators):
    def decor(layer, mask, pad, w_u, h_u, cfg):
        for item in decorators:
            item(layer, mask, pad, w_u, h_u, cfg)

    return decor


def draw_global_plus(canvas: Image.Image, cfg: dict, cx_u: float, cy_u: float, arm_u: float, width_u: float, color: str):
    overlay = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    cx = OFFSET + cx_u * UNIT
    cy = OFFSET + cy_u * UNIT
    draw_plus(
        overlay,
        cx,
        cy,
        arm_u * UNIT,
        max(2, width_u * UNIT),
        color,
        cfg["style"],
        cfg.get("shadow", "#111715"),
    )
    canvas.alpha_composite(overlay)


def draw_ring(canvas: Image.Image, cfg: dict, x_u: float, y_u: float, w_u: float, h_u: float, r_u: float, color: str, width_u: float = 2.0, alpha: int = 255):
    overlay = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    x1 = OFFSET + x_u * UNIT
    y1 = OFFSET + y_u * UNIT
    x2 = OFFSET + (x_u + w_u) * UNIT
    y2 = OFFSET + (y_u + h_u) * UNIT
    draw.rounded_rectangle(
        (x1, y1, x2, y2),
        radius=r_u * UNIT,
        outline=rgba(color, alpha),
        width=max(1, round(width_u * UNIT)),
    )
    canvas.alpha_composite(overlay)


def motif_stack(canvas: Image.Image, cfg: dict) -> None:
    style = cfg["style"]
    shadow = cfg.get("shadow", "#111715")
    alpha = cfg.get("sheet_alpha", 255)

    composite_shape(
        canvas,
        card_layer(23, 26, 5.5, -8, cfg["back"], cfg, fill_alpha=cfg.get("back_alpha", alpha)),
        19.5,
        24.0,
        cfg,
    )
    composite_shape(
        canvas,
        card_layer(23, 27, 5.5, 4, cfg["mid"], cfg, fill_alpha=cfg.get("mid_alpha", alpha)),
        25.0,
        22.5,
        cfg,
    )

    front_decor = plus_decor(9.5, 14.8, 5.7, 3.5, cfg["plus_color"], style, shadow)
    if cfg.get("tab"):
        def tab_only(layer, mask, pad, w_u, h_u, cfg_local):
            draw_tab(
                layer,
                mask,
                pad,
                w_u - 6.4,
                -1.0,
                5.0,
                11.5,
                2.3,
                cfg["tab"],
                style,
                shadow,
            )

        front_decor = combined_decor(front_decor, tab_only)
    front = card_layer(
        23,
        27,
        6.0,
        0,
        cfg["front"],
        cfg,
        decor=front_decor,
        fill_alpha=cfg.get("front_alpha", alpha),
        outline=cfg.get("front_outline"),
    )
    composite_shape(canvas, front, 26.5, 26.5, cfg)


def motif_note(canvas: Image.Image, cfg: dict) -> None:
    style = cfg["style"]
    shadow = cfg.get("shadow", "#111715")
    alpha = cfg.get("sheet_alpha", 255)

    decorations = []
    if cfg.get("fold"):
        decorations.append(fold_decor(cfg["fold"]))
    decorations.append(plus_decor(10.3, 17.0, 6.0, 3.7, cfg["plus_color"], style, shadow))
    if cfg.get("tab"):
        def tab_only(layer, mask, pad, w_u, h_u, cfg_local):
            draw_tab(
                layer,
                mask,
                pad,
                w_u - 6.7,
                -1.0,
                5.0,
                10.5,
                2.3,
                cfg["tab"],
                style,
                shadow,
            )

        decorations.append(tab_only)
    page = card_layer(
        25,
        32,
        6.0,
        cfg.get("angle", -2),
        cfg["front"],
        cfg,
        decor=combined_decor(*decorations),
        fill_alpha=cfg.get("front_alpha", alpha),
        outline=cfg.get("front_outline"),
    )
    composite_shape(canvas, page, 24.0, 24.0, cfg)


def motif_cards(canvas: Image.Image, cfg: dict) -> None:
    style = cfg["style"]
    shadow = cfg.get("shadow", "#111715")
    composite_shape(
        canvas,
        card_layer(25, 19, 5.0, -7, cfg["back"], cfg),
        19.0,
        22.0,
        cfg,
    )
    front = card_layer(
        25,
        20,
        5.0,
        5,
        cfg["front"],
        cfg,
        decor=plus_decor(12.5, 10.0, 5.3, 3.6, cfg["plus_color"], style, shadow),
        outline=cfg.get("front_outline"),
    )
    composite_shape(canvas, front, 27.5, 25.5, cfg)


def motif_bookmark(canvas: Image.Image, cfg: dict) -> None:
    style = cfg["style"]
    shadow = cfg.get("shadow", "#111715")
    alpha = cfg.get("sheet_alpha", 255)

    def bookmark_decor(layer, mask, pad, w_u, h_u, cfg_local):
        draw_tab(
            layer,
            mask,
            pad,
            3.0,
            2.2,
            w_u - 6.0,
            6.4,
            3.0,
            cfg["band"],
            style,
            shadow,
        )
        px, py = local_xy(pad, w_u * 0.5, 18.6)
        draw_plus(
            layer,
            px,
            py,
            6.0 * UNIT,
            3.8 * UNIT,
            cfg["plus_color"],
            style,
            shadow,
        )

    bookmark = card_layer(
        25,
        33,
        5.5,
        cfg.get("angle", 0),
        cfg["front"],
        cfg,
        decor=bookmark_decor,
        fill_alpha=cfg.get("front_alpha", alpha),
        shape="bookmark",
        notch_u=9.5,
    )
    composite_shape(canvas, bookmark, 24.0, 24.0, cfg)

    if cfg.get("spark"):
        sx = OFFSET + 37.0 * UNIT
        sy = OFFSET + 11.0 * UNIT
        spark = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
        draw = ImageDraw.Draw(spark)
        r = 3.4 * UNIT
        draw.polygon(
            [
                (sx, sy - r),
                (sx + r * 0.28, sy - r * 0.28),
                (sx + r, sy),
                (sx + r * 0.28, sy + r * 0.28),
                (sx, sy + r),
                (sx - r * 0.28, sy + r * 0.28),
                (sx - r, sy),
                (sx - r * 0.28, sy - r * 0.28),
            ],
            fill=rgba(cfg["spark"]),
        )
        canvas.alpha_composite(spark)


def motif_book(canvas: Image.Image, cfg: dict) -> None:
    style = cfg["style"]
    shadow = cfg.get("shadow", "#111715")
    alpha = cfg.get("page_alpha", 255)
    line_decor = (
        page_lines_decor(cfg.get("line", cfg["spine"]), 140)
        if cfg.get("line")
        else None
    )
    left = card_layer(
        18,
        25,
        4.5,
        -8,
        cfg["page_left"],
        cfg,
        decor=line_decor,
        fill_alpha=alpha,
    )
    right = card_layer(
        18,
        25,
        4.5,
        8,
        cfg["page_right"],
        cfg,
        decor=line_decor,
        fill_alpha=alpha,
    )
    composite_shape(canvas, left, 16.8, 26.2, cfg)
    composite_shape(canvas, right, 31.2, 26.2, cfg)

    spine = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    sd = ImageDraw.Draw(spine)
    x = OFFSET + 24.0 * UNIT
    rounded_line(
        sd,
        [(x, OFFSET + 18.8 * UNIT), (x, OFFSET + 38.2 * UNIT)],
        rgba(cfg["spine"]),
        round(2.2 * UNIT),
    )
    canvas.alpha_composite(spine)

    draw_global_plus(canvas, cfg, 24.0, 11.5, 5.0, 3.6, cfg["plus_color"])


def motif_seal(canvas: Image.Image, cfg: dict) -> None:
    style = cfg["style"]
    shadow = cfg.get("shadow", "#111715")
    if cfg.get("ring"):
        draw_ring(
            canvas,
            cfg,
            8.2,
            8.2,
            31.6,
            31.6,
            10.2,
            cfg["ring"],
            width_u=1.8,
            alpha=150 if style in {"glass", "clay"} else 255,
        )
    seal = card_layer(
        22,
        22,
        7.0,
        cfg.get("angle", 0),
        cfg["front"],
        cfg,
        decor=plus_decor(11.0, 11.0, 6.0, 4.1, cfg["plus_color"], style, shadow),
        fill_alpha=cfg.get("front_alpha", 255),
        outline=cfg.get("front_outline"),
    )
    composite_shape(canvas, seal, 24.0, 24.0, cfg)
    if cfg.get("dot"):
        dot = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
        draw = ImageDraw.Draw(dot)
        cx = OFFSET + 36.0 * UNIT
        cy = OFFSET + 36.0 * UNIT
        r = 2.1 * UNIT
        draw.ellipse((cx - r, cy - r, cx + r, cy + r), fill=rgba(cfg["dot"]))
        canvas.alpha_composite(dot)


CONFIGS = [
    {
        "id": "01", "slug": "pine-stack", "name": "松墨叠笺", "family": "纸感扁平", "style": "paper",
        "motif": "stack", "bg1": "#3D564C", "bg2": "#172820", "glow": "#8FB6A3", "shadow": "#0D1B16",
        "back": ("#99AC8D", "#667A5F"), "mid": ("#E7DFCE", "#C8BCA6"), "front": ("#FFF9EE", "#E9DEC7"),
        "tab": "#DF6255", "plus_color": "#20372F",
    },
    {
        "id": "02", "slug": "butter-note", "name": "奶油便笺", "family": "纸感扁平", "style": "paper",
        "motif": "note", "bg1": "#F7E4AE", "bg2": "#D2A652", "glow": "#FFF7D9", "shadow": "#694B1F",
        "front": ("#FFFDF5", "#F1E3C1"), "fold": "#DFCDA2", "tab": "#3E8E85", "plus_color": "#22342F",
        "angle": -3,
    },
    {
        "id": "03", "slug": "oat-cards", "name": "燕麦卡片", "family": "纸感扁平", "style": "paper",
        "motif": "cards", "bg1": "#D4C2A8", "bg2": "#8F7862", "glow": "#F2E5CE", "shadow": "#3E2F23",
        "back": ("#F4E6CB", "#D9C19B"), "front": ("#FFFAEF", "#E8D8BC"), "plus_color": "#4B6F9E",
    },
    {
        "id": "04", "slug": "sage-bookmark", "name": "鼠尾草书签", "family": "纸感扁平", "style": "paper",
        "motif": "bookmark", "bg1": "#B4C3A5", "bg2": "#6D8161", "glow": "#E8F1DE", "shadow": "#263420",
        "front": ("#FFFCF2", "#E5D8BE"), "band": "#E2B24B", "plus_color": "#29483D",
    },
    {
        "id": "05", "slug": "sky-clay-stack", "name": "雾蓝软糖", "family": "柔和立体", "style": "clay",
        "motif": "stack", "bg1": "#9AB9EF", "bg2": "#3A5C9B", "glow": "#F1F7FF", "shadow": "#1C315E",
        "back": ("#D0DFF8", "#829FD9"), "mid": ("#F8DFB8", "#D5AC77"), "front": ("#FFF7E8", "#F0DBB8"),
        "tab": "#EF7665", "plus_color": "#2F4B85",
    },
    {
        "id": "06", "slug": "mint-clay-book", "name": "薄荷奶冻", "family": "柔和立体", "style": "clay",
        "motif": "book", "bg1": "#85D4C6", "bg2": "#2C817A", "glow": "#E4FFF8", "shadow": "#154D49",
        "page_left": ("#FFF9EA", "#EFDDB9"), "page_right": ("#FFFDF5", "#F4E4C9"),
        "spine": "#245049", "plus_color": "#F2B953", "line": "#B8AF97",
    },
    {
        "id": "07", "slug": "peach-clay-note", "name": "杏桃果冻", "family": "柔和立体", "style": "clay",
        "motif": "note", "bg1": "#F7C3A3", "bg2": "#D77961", "glow": "#FFF1E5", "shadow": "#6E2E24",
        "front": ("#FFF8EC", "#F4DCBF"), "fold": "#E7BC91", "tab": "#8FA477", "plus_color": "#543B67",
        "angle": -3,
    },
    {
        "id": "08", "slug": "grape-clay-seal", "name": "葡萄软糖", "family": "柔和立体", "style": "clay",
        "motif": "seal", "bg1": "#B28BC6", "bg2": "#66447D", "glow": "#F8E8FF", "shadow": "#332043",
        "front": ("#FFF5E4", "#F0DABD"), "ring": "#FFF7ED", "plus_color": "#F1B94F", "dot": "#A7C6A8",
    },
    {
        "id": "09", "slug": "aurora-glass-stack", "name": "极光松墨", "family": "玻璃光感", "style": "glass",
        "motif": "stack", "bg1": "#0F322D", "bg2": "#3A8A78", "glow": "#8DE7C8", "glow2": "#B5F7DD",
        "shadow": "#061815", "back": ("#B5E3D4", "#5DA28F"), "mid": ("#E7F8F1", "#9CC6B9"),
        "front": ("#FBFFFC", "#CDE7DD"), "tab": "#FF8B73", "plus_color": "#143A32",
        "sheet_alpha": 216, "back_alpha": 160, "mid_alpha": 188,
    },
    {
        "id": "10", "slug": "glacier-glass-book", "name": "冰川靛蓝", "family": "玻璃光感", "style": "glass",
        "motif": "book", "bg1": "#15285E", "bg2": "#4C86C9", "glow": "#8CDDF7", "glow2": "#E7F8FF",
        "shadow": "#0A1737", "page_left": ("#F7FDFF", "#B9DCEA"), "page_right": ("#FFFFFF", "#D1EAF5"),
        "spine": "#18355E", "plus_color": "#FFD66B", "line": "#8EB6C8", "page_alpha": 224,
    },
    {
        "id": "11", "slug": "amber-glass-note", "name": "琥珀玻璃", "family": "玻璃光感", "style": "glass",
        "motif": "note", "bg1": "#4A2C11", "bg2": "#B57B25", "glow": "#FFE2A0", "glow2": "#FFF1C6",
        "shadow": "#271505", "front": ("#FFE7AF", "#CB8E36"), "fold": "#A7651E", "tab": "#2F6F6A",
        "plus_color": "#FFF9EC", "angle": -2, "sheet_alpha": 225,
    },
    {
        "id": "12", "slug": "plum-glass-bookmark", "name": "梅子星云", "family": "玻璃光感", "style": "glass",
        "motif": "bookmark", "bg1": "#311849", "bg2": "#964FA9", "glow": "#FF9BCB", "glow2": "#FFD0E7",
        "shadow": "#1A0B29", "front": ("#FFF8ED", "#E4D3C9"), "band": "#FFD166",
        "plus_color": "#4A2B5E", "spark": "#FFD166", "sheet_alpha": 234,
    },
    {
        "id": "13", "slug": "pine-print-stack", "name": "墨绿刊物", "family": "复古印刷", "style": "editorial",
        "motif": "stack", "bg1": "#F5ECD9", "bg2": "#EBDDC2", "glow": "#FFFFFF", "shadow": "#17251F",
        "border": "#1E3029", "back": ("#7D8867", "#7D8867"), "mid": ("#DF6255", "#DF6255"),
        "front": ("#20372F", "#20372F"), "tab": "#E7B34E", "plus_color": "#FFF7E5",
    },
    {
        "id": "14", "slug": "cobalt-print-book", "name": "钴蓝海报", "family": "复古印刷", "style": "editorial",
        "motif": "book", "bg1": "#2F4E9B", "bg2": "#2A4589", "glow": "#8EB4FF", "shadow": "#17264C",
        "border": "#F4EAD4", "page_left": ("#F6E7BD", "#E4CF98"), "page_right": ("#FFF6E3", "#EEDAB0"),
        "spine": "#1C2F58", "plus_color": "#FFF8EA", "line": "#B99D5D",
    },
    {
        "id": "15", "slug": "mustard-print-note", "name": "芥末报纸", "family": "复古印刷", "style": "editorial",
        "motif": "note", "bg1": "#E3B541", "bg2": "#D6A533", "glow": "#FFF0B8", "shadow": "#2A2718",
        "border": "#1F2F2B", "front": ("#263D35", "#1E302A"), "fold": "#4C8F85", "tab": "#D96854",
        "plus_color": "#FFF4DA", "angle": -2,
    },
    {
        "id": "16", "slug": "violet-print-seal", "name": "紫罗兰印章", "family": "复古印刷", "style": "editorial",
        "motif": "seal", "bg1": "#6D4BA3", "bg2": "#5B3B8D", "glow": "#C2A5FF", "shadow": "#29183E",
        "border": "#F7E9D5", "front": ("#F8EBD6", "#E6D2B0"), "ring": "#F7E9D5",
        "plus_color": "#F2C84B", "dot": "#A7C6A8",
    },
]


def build_icon(cfg: dict) -> Image.Image:
    canvas = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    mask = circle_mask()
    draw_background(canvas, cfg, mask)

    motif = cfg["motif"]
    {
        "stack": motif_stack,
        "note": motif_note,
        "cards": motif_cards,
        "bookmark": motif_bookmark,
        "book": motif_book,
        "seal": motif_seal,
    }[motif](canvas, cfg)

    # Keep every internal shadow/glow inside the circular FAB silhouette.
    canvas.putalpha(ImageChops.multiply(canvas.getchannel("A"), mask))
    return canvas.resize((SIZE, SIZE), Image.Resampling.LANCZOS)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for cfg in CONFIGS:
        image = build_icon(cfg)
        target = OUT / f"{cfg['id']}-{cfg['slug']}.png"
        image.save(target, optimize=True)
        print(target)


if __name__ == "__main__":
    main()
