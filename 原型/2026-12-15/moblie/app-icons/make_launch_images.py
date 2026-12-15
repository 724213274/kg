from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


ROOT = Path(__file__).resolve().parent
ICON_PATH = ROOT / "source" / "icon-master-1024.png"
OUT = ROOT / "launch"

BACKGROUND = "#F5F0E6"
INK = "#202624"
SUBTEXT = "#6B716C"
CORAL = "#DF6255"

ANDROID = {
    "mipmap-mdpi": (450, 800),
    "mipmap-hdpi": (720, 1280),
    "mipmap-xhdpi": (720, 1280),
    "mipmap-xxhdpi": (1080, 1920),
    "mipmap-xxxhdpi": (1242, 2208),
}

IOS = {
    "Default@2x.png": (750, 1334),
    "Default@3x-1.png": (1125, 2436),
    "Default@3x-2.png": (2436, 1125),
    "Default@3x-3.png": (1125, 2436),
    "Default@3x-4.png": (2436, 1125),
    "Default@3x.png": (1242, 2208),
}


def font(path: str, size: int) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    try:
        return ImageFont.truetype(path, size)
    except OSError:
        return ImageFont.load_default()


def rounded_mask(size: int, radius: int) -> Image.Image:
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, size - 1, size - 1),
        radius=radius,
        fill=255,
    )
    return mask


def make_launch(size: tuple[int, int], icon_source: Image.Image) -> Image.Image:
    width, height = size
    short = min(width, height)
    image = Image.new("RGB", size, BACKGROUND)
    draw = ImageDraw.Draw(image)
    grey = Image.new("L", size, 128)

    icon_size = round(short * 0.30)
    icon = icon_source.resize((icon_size, icon_size), Image.Resampling.LANCZOS)
    icon_x = (width - icon_size) // 2
    icon_y = round(height * 0.34 - icon_size / 2)
    image.paste(icon, (icon_x, icon_y), rounded_mask(icon_size, round(icon_size * 0.22)))

    title_font = font("C:/Windows/Fonts/msyhbd.ttc", round(short * 0.075))
    subtitle_font = font("C:/Windows/Fonts/msyh.ttc", round(short * 0.027))
    title = "今日有进"
    subtitle = "把进步写进每一页"
    title_box = draw.textbbox((0, 0), title, font=title_font)
    title_w = title_box[2] - title_box[0]
    title_y = icon_y + icon_size + round(short * 0.07)
    draw.text(
        ((width - title_w) / 2, title_y),
        title,
        fill=INK,
        font=title_font,
    )

    sub_box = draw.textbbox((0, 0), subtitle, font=subtitle_font)
    sub_w = sub_box[2] - sub_box[0]
    sub_y = title_y + round(short * 0.105)
    draw.text(
        ((width - sub_w) / 2, sub_y),
        subtitle,
        fill=SUBTEXT,
        font=subtitle_font,
    )

    dot_r = max(3, round(short * 0.0045))
    gap = round(short * 0.025)
    dot_y = sub_y + round(short * 0.075)
    total = gap * 6
    start_x = (width - total) // 2
    for index in range(7):
        x = start_x + index * gap
        color = CORAL if index == 6 else INK
        draw.ellipse(
            (x - dot_r, dot_y - dot_r, x + dot_r, dot_y + dot_r),
            fill=color,
        )
    grey.close()
    return image


def main() -> None:
    icon = Image.open(ICON_PATH).convert("RGB")
    for folder, size in ANDROID.items():
        target = OUT / "android" / folder / "launch_image.png"
        target.parent.mkdir(parents=True, exist_ok=True)
        make_launch(size, icon).save(target)
    for name, size in IOS.items():
        target = OUT / "ios" / name
        target.parent.mkdir(parents=True, exist_ok=True)
        make_launch(size, icon).save(target)
    print(OUT)


if __name__ == "__main__":
    main()
