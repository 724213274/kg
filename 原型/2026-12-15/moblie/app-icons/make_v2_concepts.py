from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


ROOT = Path(__file__).resolve().parent
CONCEPT_DIR = ROOT / "concepts-v2"

S = 3
SIZE = 1024
CANVAS = SIZE * S

BG = "#16231F"
BG_2 = "#1B2C27"
PINE = "#1E2B27"
PAPER = "#F6F8F8"
WHITE = "#FFFFFF"
HAIR = "#DCE5E3"
SLATE = "#73827E"
CORAL = "#E2574C"
OLIVE = "#778445"
SHADOW = "#0B1512"


def pt(x: float, y: float) -> tuple[int, int]:
    return round(x * S), round(y * S)


def w(value: float) -> int:
    return round(value * S)


def stroke(
    draw: ImageDraw.ImageDraw,
    points: list[tuple[float, float]],
    fill: str,
    thickness: float,
) -> None:
    scaled = [pt(x, y) for x, y in points]
    draw.line(scaled, fill=fill, width=w(thickness), joint="curve")
    r = w(thickness) / 2
    for x, y in scaled:
        draw.ellipse((x - r, y - r, x + r, y + r), fill=fill)


def base_field(rings: bool = True) -> tuple[Image.Image, ImageDraw.ImageDraw]:
    image = Image.new("RGB", (CANVAS, CANVAS), BG)
    draw = ImageDraw.Draw(image)
    if rings:
        for inset, color in [(118, "#1A2A25"), (180, "#1D2E29")]:
            draw.ellipse(
                (*pt(inset, inset), *pt(1024 - inset, 1024 - inset)),
                fill=color,
            )
        draw.ellipse(
            (*pt(172, 172), *pt(852, 852)),
            fill=BG,
        )
    return image, draw


def seven_marks(draw: ImageDraw.ImageDraw, y: float = 798) -> None:
    xs = [344, 400, 456, 512, 568, 624, 680]
    for index, x in enumerate(xs):
        color = OLIVE if index < 5 else PAPER
        stroke(draw, [(x, y - 13), (x, y + 13)], color, 10)


def concept_foldmark() -> Image.Image:
    image, draw = base_field()
    points = [(292, 582), (438, 690), (724, 355)]
    stroke(draw, [(x + 18, y + 22) for x, y in points], SHADOW, 112)
    stroke(draw, [(x + 8, y + 14) for x, y in points], OLIVE, 104)
    stroke(draw, points, PAPER, 92)

    # Folded paper edge: a porcelain facet on the long arm.
    draw.polygon(
        [pt(590, 512), pt(622, 478), pt(691, 534), pt(658, 568)],
        fill=HAIR,
    )
    draw.polygon(
        [pt(624, 478), pt(642, 500), pt(591, 512)],
        fill=WHITE,
    )

    # Coral bookmark/accent integrated into the fold joint.
    stroke(draw, [(360, 608), (426, 657)], CORAL, 28)

    # Page corner at the rising tip.
    draw.polygon(
        [pt(686, 354), pt(744, 368), pt(724, 418)],
        fill=HAIR,
    )
    draw.polygon(
        [pt(686, 354), pt(724, 418), pt(691, 397)],
        fill=WHITE,
    )
    seven_marks(draw)
    return image.resize((SIZE, SIZE), Image.Resampling.LANCZOS)


def concept_single_page() -> Image.Image:
    image, draw = base_field()
    # Back shadow sheet.
    draw.polygon(
        [pt(260, 296), pt(744, 240), pt(806, 720), pt(318, 786)],
        fill=SHADOW,
    )
    draw.polygon(
        [pt(236, 276), pt(724, 224), pt(786, 700), pt(294, 764)],
        fill=PAPER,
    )
    # Cut folded corner.
    draw.polygon(
        [pt(620, 236), pt(724, 224), pt(742, 328)],
        fill=HAIR,
    )
    draw.polygon(
        [pt(620, 236), pt(742, 328), pt(650, 316)],
        fill=WHITE,
    )
    draw.line(
        [pt(620, 236), pt(650, 316), pt(742, 328)],
        fill=SLATE,
        width=w(8),
        joint="curve",
    )
    # Quiet ruled marks, not literal text lines.
    for start, end in [
        ((336, 428), (488, 408)),
        ((330, 504), (452, 487)),
        ((326, 580), (390, 571)),
    ]:
        stroke(draw, [start, end], "#C3CECC", 11)
    # Coral rising underline, thinner and editorial.
    stroke(draw, [(340, 674), (484, 652), (676, 390)], CORAL, 36)
    # Seven marks live inside the page footer.
    xs = [360, 410, 460, 510, 560, 610, 660]
    for index, x in enumerate(xs):
        stroke(
            draw,
            [(x, 704 - index * 5), (x, 722 - index * 5)],
            OLIVE if index < 5 else CORAL,
            8,
        )
    return image.resize((SIZE, SIZE), Image.Resampling.LANCZOS)


def concept_spine() -> Image.Image:
    image, draw = base_field()
    # Two restrained paper leaves forming a custom N-like book spine.
    stroke(draw, [(334, 694), (334, 324)], SHADOW, 150)
    stroke(draw, [(690, 694), (690, 324)], SHADOW, 150)
    draw.polygon(
        [pt(290, 324), pt(382, 324), pt(382, 682), pt(290, 720)],
        fill=WHITE,
    )
    draw.polygon(
        [pt(642, 324), pt(734, 324), pt(734, 720), pt(642, 682)],
        fill=PAPER,
    )
    stroke(draw, [(350, 688), (678, 346)], PAPER, 82)
    stroke(draw, [(382, 692), (670, 382)], HAIR, 18)
    # Coral bookmark emerges above the fold.
    draw.polygon(
        [pt(570, 248), pt(626, 248), pt(626, 414), pt(598, 382), pt(570, 414)],
        fill=CORAL,
    )
    seven_marks(draw)
    return image.resize((SIZE, SIZE), Image.Resampling.LANCZOS)


def rounded_mask(size: int, radius: int) -> Image.Image:
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, size - 1, size - 1),
        radius=radius,
        fill=255,
    )
    return mask


def make_sheet(images: list[tuple[str, Image.Image]]) -> None:
    width, height = 1500, 760
    sheet = Image.new("RGB", (width, height), "#F4F7F8")
    draw = ImageDraw.Draw(sheet)
    title = ImageFont.truetype("C:/Windows/Fonts/msyhbd.ttc", 42)
    label = ImageFont.truetype("C:/Windows/Fonts/msyh.ttc", 24)
    small = ImageFont.truetype("C:/Windows/Fonts/msyh.ttc", 18)
    draw.text((72, 48), "进步笔记 · 第二代 App Icon 方向", fill="#1B2220", font=title)
    draw.text(
        (74, 108),
        "从通用书本插画收敛为更强、更现代的图形品牌符号",
        fill="#5E6B68",
        font=label,
    )
    for index, (name, icon) in enumerate(images):
        x = 72 + index * 474
        big = icon.resize((326, 326), Image.Resampling.LANCZOS)
        sheet.paste(big, (x, 190), rounded_mask(326, 80))
        draw.text((x, 540), name, fill="#1B2220", font=label)
        tiny = icon.resize((58, 58), Image.Resampling.LANCZOS)
        sheet.paste(tiny, (x, 586), rounded_mask(58, 13))
        draw.text((x + 76, 602), "58px 可识别性", fill="#5E6B68", font=small)
    sheet.save(ROOT / "concepts-v2" / "concept-sheet.png")


def main() -> None:
    CONCEPT_DIR.mkdir(parents=True, exist_ok=True)
    concepts = [
        ("A · Paper Fold / 折纸进度勾", concept_foldmark()),
        ("B · Rising Page / 折角进步页", concept_single_page()),
        ("C · Ink Spine / 墨脊书页", concept_spine()),
    ]
    for name, icon in concepts:
        slug = name[0]
        icon.save(CONCEPT_DIR / f"concept-{slug}-1024.png")
    make_sheet(concepts)


if __name__ == "__main__":
    main()
