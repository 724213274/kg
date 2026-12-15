from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

from make_v3_concepts import ink_stack


ROOT = Path(__file__).resolve().parent
SOURCE_DIR = ROOT / "source"
CONCEPT_DIR = ROOT / "concepts"

S = 4
SIZE = 1024
CANVAS = SIZE * S

PINE = "#1E2B27"
PINE_DEEP = "#14211D"
PAPER = "#F4F7F8"
WHITE = "#FFFFFF"
GRAPHITE = "#1B2220"
SLATE = "#5E6B68"
CORAL = "#E2574C"
OLIVE = "#6F7B3A"
HAIRLINE = "#D7E0DE"


def pt(x: float, y: float) -> tuple[int, int]:
    return (round(x * S), round(y * S))


def width(value: float) -> int:
    return round(value * S)


def rounded_line(
    draw: ImageDraw.ImageDraw,
    points: list[tuple[float, float]],
    fill: str,
    thickness: float,
) -> None:
    scaled = [pt(x, y) for x, y in points]
    draw.line(scaled, fill=fill, width=width(thickness), joint="curve")
    radius = width(thickness) / 2
    for x, y in scaled:
        draw.ellipse(
            (x - radius, y - radius, x + radius, y + radius),
            fill=fill,
        )


def draw_primary() -> Image.Image:
    image = Image.new("RGB", (CANVAS, CANVAS), PINE)
    draw = ImageDraw.Draw(image)

    # A restrained deeper field gives the icon a crafted edge without a gradient.
    draw.ellipse(
        (pt(116, 96)[0], pt(116, 96)[1], pt(908, 888)[0], pt(908, 888)[1]),
        fill=PINE_DEEP,
    )

    # Notebook shadow / binding edge.
    rounded_line(
        draw,
        [(260, 750), (512, 708), (764, 750)],
        "#0D1714",
        22,
    )

    # Open notebook pages, deliberately bold enough to survive 48 px.
    draw.polygon(
        [pt(222, 333), pt(492, 274), pt(492, 708), pt(248, 760)],
        fill=PAPER,
    )
    draw.polygon(
        [pt(532, 274), pt(802, 333), pt(776, 760), pt(532, 708)],
        fill=WHITE,
    )

    # Page folds and spine.
    draw.polygon(
        [pt(222, 333), pt(248, 760), pt(222, 742), pt(196, 350)],
        fill=HAIRLINE,
    )
    draw.polygon(
        [pt(802, 333), pt(828, 350), pt(802, 742), pt(776, 760)],
        fill=HAIRLINE,
    )
    draw.rectangle(
        (pt(492, 274)[0], pt(492, 274)[1], pt(532, 708)[0], pt(532, 708)[1]),
        fill=HAIRLINE,
    )
    rounded_line(draw, [(512, 294), (512, 692)], SLATE, 7)

    # Ruled study notes: short, softened lines read as writing at launcher sizes.
    for start, end in [
        ((288, 405), (432, 378)),
        ((288, 478), (448, 446)),
        ((288, 551), (407, 527)),
    ]:
        rounded_line(draw, [start, end], "#AAB7B4", 10)

    for start, end in [
        ((576, 378), (722, 406)),
        ((568, 447), (735, 481)),
        ((568, 520), (680, 545)),
    ]:
        rounded_line(draw, [start, end], "#AAB7B4", 10)

    # Signature: one coral progress/check stroke climbing across the page.
    rounded_line(
        draw,
        [(320, 592), (446, 660), (708, 370)],
        CORAL,
        42,
    )

    # Seven-day study rhythm; small, quiet, and outside the adaptive safe crop.
    xs = [344, 400, 456, 512, 568, 624, 680]
    for index, x in enumerate(xs):
        height = 24 if index not in (5, 6) else 34
        rounded_line(
            draw,
            [(x, 786 - height / 2), (x, 786 + height / 2)],
            OLIVE if index < 5 else PAPER,
            10,
        )

    return image.resize((SIZE, SIZE), Image.Resampling.LANCZOS)


def rounded_mask(size: int, radius: int) -> Image.Image:
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, size - 1, size - 1),
        radius=radius,
        fill=255,
    )
    return mask


def font(path: str, size: int) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    try:
        return ImageFont.truetype(path, size)
    except OSError:
        return ImageFont.load_default()


def draw_preview(icon: Image.Image) -> None:
    board = Image.new("RGB", (1600, 1000), PAPER)
    draw = ImageDraw.Draw(board)
    title_font = font("C:/Windows/Fonts/msyhbd.ttc", 46)
    label_font = font("C:/Windows/Fonts/msyh.ttc", 23)
    small_font = font("C:/Windows/Fonts/msyh.ttc", 18)

    draw.text((86, 62), "今日有进 · App Icon System", fill=GRAPHITE, font=title_font)
    draw.text(
        (88, 126),
        "墨叠纸页 / 珊瑚书签 / 七日页脚点阵",
        fill=SLATE,
        font=label_font,
    )

    large = icon.resize((468, 468), Image.Resampling.LANCZOS)
    board.paste(large, (86, 218), rounded_mask(468, 112))
    draw.text((86, 714), "主图标 · 1024 母版", fill=GRAPHITE, font=label_font)

    draw.rounded_rectangle(
        (636, 202, 1516, 846),
        radius=28,
        fill="#E7ECEC",
    )
    draw.text((686, 232), "系统裁切预览", fill=GRAPHITE, font=label_font)

    rounded = icon.resize((258, 258), Image.Resampling.LANCZOS)
    board.paste(rounded, (688, 310), rounded_mask(258, 62))
    draw.text((700, 590), "圆角方形", fill=SLATE, font=small_font)

    circle = icon.resize((228, 228), Image.Resampling.LANCZOS)
    circle_mask = Image.new("L", (228, 228), 0)
    ImageDraw.Draw(circle_mask).ellipse((0, 0, 227, 227), fill=255)
    board.paste(circle, (1006, 324), circle_mask)
    draw.text((1042, 590), "圆形", fill=SLATE, font=small_font)

    adaptive = icon.resize((222, 222), Image.Resampling.LANCZOS)
    board.paste(adaptive, (1274, 328), rounded_mask(222, 54))
    draw.text((1282, 590), "Android 自适应", fill=SLATE, font=small_font)

    # Real small-size readability.
    draw.text((690, 672), "小尺寸检查", fill=GRAPHITE, font=small_font)
    x = 690
    for size in (96, 72, 48):
        small = icon.resize((size, size), Image.Resampling.LANCZOS)
        board.paste(small, (x, 730), rounded_mask(size, round(size * 0.22)))
        draw.text(
            (x, 730 + size + 8),
            f"{size}px",
            fill=SLATE,
            font=small_font,
        )
        x += size + 62

    draw.text(
        (86, 868),
        "无文字、无渐变、无 3D；主体保持在自适应安全区内，适合 48px 启动图标。",
        fill=SLATE,
        font=small_font,
    )
    board.save(ROOT / "preview.png")


def main() -> None:
    SOURCE_DIR.mkdir(parents=True, exist_ok=True)
    CONCEPT_DIR.mkdir(parents=True, exist_ok=True)
    icon = ink_stack()
    icon.save(SOURCE_DIR / "icon-master-1024.png")
    icon.save(CONCEPT_DIR / "progress-page-1024.png")
    draw_preview(icon)
    print(SOURCE_DIR / "icon-master-1024.png")


if __name__ == "__main__":
    main()
