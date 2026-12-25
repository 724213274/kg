from __future__ import annotations

from pathlib import Path


ROOT = Path(__file__).resolve().parent
OUT = ROOT / "icons"

INACTIVE = "#6F7B78"
PINE = "#1E2B27"
GRAPHITE = "#1B2220"
IVORY = "#F5F0E6"
PAPER = "#FFF9ED"
PAPER_2 = "#D8D2C3"
SAGE = "#7D8867"
CORAL = "#DF6255"
GOLD = "#E7B34D"
STAMP_GREEN = "#5F765A"
STAMP_TERRA = "#C66A4B"


def svg(defs: str, body: str) -> str:
    return (
        '<svg width="48" height="48" viewBox="0 0 48 48" fill="none" '
        'xmlns="http://www.w3.org/2000/svg">\n'
        f"  {defs}\n"
        f"{body}\n"
        "</svg>\n"
    )


def stroke_attrs(color: str = INACTIVE, width: float = 3.2, opacity: float = 1) -> str:
    extra = f' stroke-opacity="{opacity}"' if opacity < 1 else ""
    return (
        f'stroke="{color}" stroke-width="{width}" '
        f'stroke-linecap="round" stroke-linejoin="round"{extra}'
    )


DEFS = {
    "clay_blue": (
        '<defs>'
        '<linearGradient id="clayBlue" x1="9" y1="7" x2="38" y2="42" gradientUnits="userSpaceOnUse">'
        '<stop stop-color="#9AB9EF"/><stop offset="1" stop-color="#3A5C9B"/>'
        '</linearGradient>'
        '<linearGradient id="clayCream" x1="16" y1="10" x2="34" y2="39" gradientUnits="userSpaceOnUse">'
        '<stop stop-color="#FFF9EA"/><stop offset="1" stop-color="#EFD9B4"/>'
        '</linearGradient>'
        "</defs>"
    )
}


ICONS: dict[str, tuple[str, str]] = {
    # A. 墨叠笺：纸页 + 纸页头像
    "a-paper-note-inactive.svg": (
        "",
        f"""  <g transform="rotate(-7 20 24)" {stroke_attrs(INACTIVE, 3, 0.55)}>
    <rect x="9" y="11" width="21" height="26" rx="5"/>
  </g>
  <g transform="rotate(4 26 23)" {stroke_attrs(INACTIVE, 3, 0.8)}>
    <rect x="13" y="9" width="22" height="27" rx="5.5"/>
  </g>
  <rect x="16" y="14" width="22" height="27" rx="6" {stroke_attrs(INACTIVE, 3.2)}/>
  <rect x="29.5" y="13.5" width="5.5" height="12" rx="2.3" {stroke_attrs(INACTIVE, 2.6, 0.72)}/>
  <path d="M21 24H31M21 30H28" {stroke_attrs(INACTIVE, 2.5)}/>""",
    ),
    "a-paper-note-active.svg": (
        "",
        """  <g transform="rotate(-7 20 24)">
    <rect x="9" y="11" width="21" height="26" rx="5" fill="#7D8867"/>
  </g>
  <g transform="rotate(4 26 23)">
    <rect x="13" y="9" width="22" height="27" rx="5.5" fill="#D8D2C3"/>
  </g>
  <rect x="16" y="14" width="22" height="27" rx="6" fill="#F5F0E6"/>
  <rect x="29.5" y="13.5" width="5.5" height="12" rx="2.3" fill="#DF6255"/>
  <path d="M21 24H31M21 30H28" stroke="#1E2B27" stroke-width="2.6" stroke-linecap="round"/>""",
    ),
    "a-paper-my-inactive.svg": (
        "",
        f"""  <g transform="rotate(-6 20 24)" {stroke_attrs(INACTIVE, 3, 0.55)}>
    <rect x="9" y="13" width="21" height="26" rx="6"/>
  </g>
  <rect x="15" y="11" width="22" height="28" rx="6" {stroke_attrs(INACTIVE, 3.2)}/>
  <rect x="29.5" y="12" width="5.5" height="12" rx="2.3" {stroke_attrs(INACTIVE, 2.6, 0.72)}/>
  <circle cx="25" cy="22" r="4.3" {stroke_attrs(INACTIVE, 2.9)}/>
  <path d="M16.5 35C17.4 30 20.4 27.5 25 27.5C29.6 27.5 32.6 30 33.5 35" {stroke_attrs(INACTIVE, 2.9)}/>""",
    ),
    "a-paper-my-active.svg": (
        "",
        """  <g transform="rotate(-6 20 24)">
    <rect x="9" y="13" width="21" height="26" rx="6" fill="#7D8867"/>
  </g>
  <rect x="15" y="11" width="22" height="28" rx="6" fill="#F5F0E6"/>
  <rect x="29.5" y="12" width="5.5" height="12" rx="2.3" fill="#DF6255"/>
  <circle cx="25" cy="22" r="4.3" fill="#1E2B27"/>
  <path d="M16.5 35C17.4 30 20.4 27.5 25 27.5C29.6 27.5 32.6 30 33.5 35" fill="#1E2B27"/>""",
    ),
    # B. 软糖：雾蓝笔记本 + 蓝底奶油头像
    "b-clay-note-inactive.svg": (
        "",
        f"""  <rect x="12" y="8" width="24" height="32" rx="7" {stroke_attrs(INACTIVE, 3.4)}/>
  <path d="M18 8V40" {stroke_attrs(INACTIVE, 2.8, 0.72)}/>
  <path d="M23 20H30M23 26H29" {stroke_attrs(INACTIVE, 2.8)}/>
  <path d="M28 8V19L31 17L34 19V8" {stroke_attrs(INACTIVE, 2.8)}/>""",
    ),
    "b-clay-note-active.svg": (
        DEFS["clay_blue"],
        """  <rect x="11" y="8" width="26" height="33" rx="8" fill="url(#clayBlue)"/>
  <rect x="16" y="11.5" width="18" height="27" rx="5" fill="url(#clayCream)"/>
  <rect x="28" y="10" width="5.5" height="13" rx="2.6" fill="#EF7665"/>
  <path d="M21 22H29M21 28H27.5" stroke="#3F5F9B" stroke-width="2.5" stroke-linecap="round"/>
  <path d="M14.2 14.5C14.4 12.2 15.8 10.7 18 10.1" stroke="#FFFFFF" stroke-opacity="0.45" stroke-width="2" stroke-linecap="round"/>
  <path d="M30.5 30.5C32 31.3 33.5 31.5 35 31" stroke="#FFFFFF" stroke-opacity="0.24" stroke-width="2" stroke-linecap="round"/>""",
    ),
    "b-clay-my-inactive.svg": (
        "",
        f"""  <circle cx="24" cy="24" r="18" {stroke_attrs(INACTIVE, 3.4)}/>
  <circle cx="24" cy="19.5" r="5.2" {stroke_attrs(INACTIVE, 3.2)}/>
  <path d="M13.2 35.8C14.8 29.5 18.7 26.2 24 26.2C29.3 26.2 33.2 29.5 34.8 35.8" {stroke_attrs(INACTIVE, 3.2)}/>""",
    ),
    "b-clay-my-active.svg": (
        DEFS["clay_blue"],
        """  <circle cx="24" cy="24" r="18" fill="url(#clayBlue)"/>
  <circle cx="24" cy="19.5" r="5.2" fill="url(#clayCream)"/>
  <path d="M13.2 35.8C14.8 29.5 18.7 26.2 24 26.2C29.3 26.2 33.2 29.5 34.8 35.8" fill="url(#clayCream)"/>
  <path d="M11.8 17.5C12.5 13.6 15.1 10.8 18.8 9.2" stroke="#FFFFFF" stroke-opacity="0.38" stroke-width="2.1" stroke-linecap="round"/>
  <circle cx="35.5" cy="12.3" r="2.1" fill="#EF7665"/>""",
    ),
    # C. 极简：开卷 + 线性个人成长
    "c-minimal-note-inactive.svg": (
        "",
        f"""  <path d="M24 14C20.2 11.5 15.3 10.6 9 12V34.5C15.3 33.1 20.2 34 24 36.5C27.8 34 32.7 33.1 39 34.5V12C32.7 10.6 27.8 11.5 24 14Z" {stroke_attrs(INACTIVE, 3.1)}/>
  <path d="M24 14V36.5" {stroke_attrs(INACTIVE, 2.5)}/>
  <path d="M14.5 19H19.5M14.5 24.5H19.5M29 21H34M29 26.5H34" {stroke_attrs(INACTIVE, 2.1, 0.7)}/>""",
    ),
    "c-minimal-note-active.svg": (
        "",
        """  <path d="M24 14C20.2 11.5 15.3 10.6 9 12V34.5C15.3 33.1 20.2 34 24 36.5C27.8 34 32.7 33.1 39 34.5V12C32.7 10.6 27.8 11.5 24 14Z" fill="#FFFFFF" stroke="#1B2220" stroke-width="3.1" stroke-linejoin="round"/>
  <path d="M24 14V36.5" stroke="#1B2220" stroke-width="2.5" stroke-linecap="round"/>
  <path d="M31 13.3V25L33.4 23.2L35.8 25V13.8" fill="#DF6255"/>
  <path d="M14.5 19H19.5M14.5 24.5H19.5M29 28.8H34" stroke="#7D8867" stroke-width="2.1" stroke-linecap="round"/>""",
    ),
    "c-minimal-my-inactive.svg": (
        "",
        f"""  <circle cx="24" cy="17" r="5.2" {stroke_attrs(INACTIVE, 3.2)}/>
  <path d="M11.5 38C12.8 30.6 17.2 26.8 24 26.8C30.8 26.8 35.2 30.6 36.5 38" {stroke_attrs(INACTIVE, 3.2)}/>
  <path d="M34.5 9C37.4 10 39 12.2 39.5 15.5C36.3 14.8 34.6 13 34.5 9Z" {stroke_attrs(INACTIVE, 2.3, 0.55)}/>""",
    ),
    "c-minimal-my-active.svg": (
        "",
        """  <circle cx="24" cy="17" r="5.2" fill="#F5F0E6" stroke="#1B2220" stroke-width="3.2"/>
  <path d="M11.5 38C12.8 30.6 17.2 26.8 24 26.8C30.8 26.8 35.2 30.6 36.5 38" stroke="#1B2220" stroke-width="3.2" stroke-linecap="round"/>
  <path d="M34.5 9C37.4 10 39 12.2 39.5 15.5C36.3 14.8 34.6 13 34.5 9Z" fill="#7D8867"/>
  <circle cx="16" cy="11.5" r="2" fill="#DF6255"/>""",
    ),
    # D. 双色墨块：选中为实心墨方，未选中为线框
    "d-tile-note-inactive.svg": (
        "",
        f"""  <rect x="7" y="7" width="34" height="34" rx="10" {stroke_attrs(INACTIVE, 3.2)}/>
  <rect x="15" y="12" width="19" height="24" rx="5" {stroke_attrs(INACTIVE, 2.8, 0.82)}/>
  <rect x="28.5" y="12" width="4.5" height="10" rx="2" {stroke_attrs(INACTIVE, 2.4, 0.7)}/>
  <path d="M20 24H28M20 29H26" {stroke_attrs(INACTIVE, 2.4)}/>""",
    ),
    "d-tile-note-active.svg": (
        "",
        """  <rect x="7" y="7" width="34" height="34" rx="10" fill="#1E2B27"/>
  <g transform="rotate(-5 24 24)">
    <rect x="14" y="12" width="20" height="24" rx="5" fill="#7D8867"/>
  </g>
  <g transform="rotate(3 27 25)">
    <rect x="17" y="13" width="20" height="24" rx="5" fill="#F5F0E6"/>
    <rect x="29.4" y="12.5" width="4.6" height="10.5" rx="2" fill="#DF6255"/>
    <path d="M21.5 23H31M21.5 28.5H28.5" stroke="#1E2B27" stroke-width="2.3" stroke-linecap="round"/>
  </g>""",
    ),
    "d-tile-my-inactive.svg": (
        "",
        f"""  <rect x="7" y="7" width="34" height="34" rx="10" {stroke_attrs(INACTIVE, 3.2)}/>
  <circle cx="24" cy="20" r="5.5" {stroke_attrs(INACTIVE, 3)}/>
  <path d="M13 34.5C14.5 28.5 18.3 25.5 24 25.5C29.7 25.5 33.5 28.5 35 34.5" {stroke_attrs(INACTIVE, 3)}/>""",
    ),
    "d-tile-my-active.svg": (
        "",
        """  <rect x="7" y="7" width="34" height="34" rx="10" fill="#1E2B27"/>
  <circle cx="24" cy="20" r="5.5" fill="#F5F0E6"/>
  <path d="M13 34.5C14.5 28.5 18.3 25.5 24 25.5C29.7 25.5 33.5 28.5 35 34.5" fill="#F5F0E6"/>
  <circle cx="34.5" cy="13.5" r="2.1" fill="#7D8867"/>""",
    ),
    # E. 墨印：绿印书本 + 陶土印头像
    "e-stamp-note-inactive.svg": (
        "",
        f"""  <rect x="9" y="9" width="30" height="30" rx="8" {stroke_attrs(INACTIVE, 3.2)}/>
  <rect x="12.5" y="12.5" width="23" height="23" rx="5.5" {stroke_attrs(INACTIVE, 1.8, 0.48)}/>
  <path d="M24 18C21.5 16.4 18.5 16 15 17V31C18.5 30 21.5 30.4 24 32C26.5 30.4 29.5 30 33 31V17C29.5 16 26.5 16.4 24 18Z" {stroke_attrs(INACTIVE, 2.5)}/>
  <path d="M24 18V32" {stroke_attrs(INACTIVE, 2.1)}/>""",
    ),
    "e-stamp-note-active.svg": (
        "",
        """  <rect x="9" y="9" width="30" height="30" rx="8" fill="#5F765A"/>
  <rect x="12.5" y="12.5" width="23" height="23" rx="5.5" stroke="#F5F0E6" stroke-opacity="0.55" stroke-width="1.8"/>
  <path d="M24 18C21.5 16.4 18.5 16 15 17V31C18.5 30 21.5 30.4 24 32C26.5 30.4 29.5 30 33 31V17C29.5 16 26.5 16.4 24 18Z" fill="#F5F0E6"/>
  <path d="M24 18V32" stroke="#5F765A" stroke-width="1.8" stroke-linecap="round"/>
  <path d="M29.5 18V26.2L31.4 24.8L33.3 26.2V18.6" fill="#DF6255"/>""",
    ),
    "e-stamp-my-inactive.svg": (
        "",
        f"""  <rect x="9" y="9" width="30" height="30" rx="8" {stroke_attrs(INACTIVE, 3.2)}/>
  <rect x="12.5" y="12.5" width="23" height="23" rx="5.5" {stroke_attrs(INACTIVE, 1.8, 0.48)}/>
  <circle cx="24" cy="20" r="4.8" {stroke_attrs(INACTIVE, 2.7)}/>
  <path d="M15.8 32.4C17.2 27.8 20 25.6 24 25.6C28 25.6 30.8 27.8 32.2 32.4" {stroke_attrs(INACTIVE, 2.7)}/>""",
    ),
    "e-stamp-my-active.svg": (
        "",
        """  <rect x="9" y="9" width="30" height="30" rx="8" fill="#C66A4B"/>
  <rect x="12.5" y="12.5" width="23" height="23" rx="5.5" stroke="#FFF4E2" stroke-opacity="0.55" stroke-width="1.8"/>
  <circle cx="24" cy="20" r="4.8" fill="#FFF4E2"/>
  <path d="M15.8 32.4C17.2 27.8 20 25.6 24 25.6C28 25.6 30.8 27.8 32.2 32.4" fill="#FFF4E2"/>""",
    ),
    # F. 成长书叶：开卷发芽 + 绿叶头像
    "f-growth-note-inactive.svg": (
        "",
        f"""  <path d="M24 17C20.5 14.8 16 14 10 15.5V34.5C16 33 20.5 33.8 24 36C27.5 33.8 32 33 38 34.5V15.5C32 14 27.5 14.8 24 17Z" {stroke_attrs(INACTIVE, 3)}/>
  <path d="M24 17V36" {stroke_attrs(INACTIVE, 2.3)}/>
  <path d="M24 17C24.2 12.4 27.2 9.2 32 8.5C31.7 13.2 29.1 16.3 24 17Z" {stroke_attrs(INACTIVE, 2.4, 0.62)}/>
  <path d="M14 21H19M14 26H19M29 21H34M29 26H34" {stroke_attrs(INACTIVE, 2, 0.62)}/>""",
    ),
    "f-growth-note-active.svg": (
        "",
        """  <path d="M24 17C20.5 14.8 16 14 10 15.5V34.5C16 33 20.5 33.8 24 36C27.5 33.8 32 33 38 34.5V15.5C32 14 27.5 14.8 24 17Z" fill="#F5F0E6" stroke="#1E2B27" stroke-width="2.8" stroke-linejoin="round"/>
  <path d="M24 17V36" stroke="#1E2B27" stroke-width="2.2" stroke-linecap="round"/>
  <path d="M24 17C24.2 12.4 27.2 9.2 32 8.5C31.7 13.2 29.1 16.3 24 17Z" fill="#7D8867"/>
  <path d="M24.5 16.5C26.7 13.8 28.8 11.7 31.2 10" stroke="#1E2B27" stroke-opacity="0.35" stroke-width="1.5" stroke-linecap="round"/>
  <path d="M14 21H19M14 26H19M29 29H34" stroke="#7D8867" stroke-width="2" stroke-linecap="round"/>""",
    ),
    "f-growth-my-inactive.svg": (
        "",
        f"""  <circle cx="24" cy="24" r="18" {stroke_attrs(INACTIVE, 3.2)}/>
  <circle cx="24" cy="20" r="5.2" {stroke_attrs(INACTIVE, 3)}/>
  <path d="M13.5 36C15 29.5 18.8 26.5 24 26.5C29.2 26.5 33 29.5 34.5 36" {stroke_attrs(INACTIVE, 3)}/>
  <path d="M35 8.5C38 9.6 39.6 12 40 15.5C36.5 14.8 35 13 35 8.5Z" {stroke_attrs(INACTIVE, 2.2, 0.55)}/>""",
    ),
    "f-growth-my-active.svg": (
        "",
        """  <circle cx="24" cy="24" r="18" fill="#7D8867"/>
  <circle cx="24" cy="20" r="5.2" fill="#F5F0E6"/>
  <path d="M13.5 36C15 29.5 18.8 26.5 24 26.5C29.2 26.5 33 29.5 34.5 36" fill="#F5F0E6"/>
  <path d="M35 8.5C38 9.6 39.6 12 40 15.5C36.5 14.8 35 13 35 8.5Z" fill="#E7B34D"/>""",
    ),
}


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for filename, (defs, body) in ICONS.items():
        (OUT / filename).write_text(svg(defs, body), encoding="utf-8")
        print(OUT / filename)


if __name__ == "__main__":
    main()
