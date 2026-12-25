from __future__ import annotations

from pathlib import Path


ROOT = Path(__file__).resolve().parent
OUT = ROOT / "icons"

INACTIVE = "#6B7774"
PINE = "#1B2220"
INK = "#1E2B27"
IVORY = "#F5F0E6"
PAPER = "#FFFBF2"
SAGE = "#7D8867"
CORAL = "#DF6255"


def svg(body: str) -> str:
    return (
        '<svg width="24" height="24" viewBox="0 0 24 24" fill="none" '
        'xmlns="http://www.w3.org/2000/svg">\n'
        f"{body}\n"
        "</svg>\n"
    )


def stroke(color: str, width: float = 1.75, opacity: float = 1) -> str:
    extra = f' stroke-opacity="{opacity}"' if opacity < 1 else ""
    return (
        f'stroke="{color}" stroke-width="{width}" '
        f'stroke-linecap="round" stroke-linejoin="round"{extra}'
    )


ICONS: dict[str, str] = {
    # A. 墨线：单片折角纸页 + 圆角头像框
    "a-ink-note-inactive.svg": f"""  <path d="M6.4 3.6H13.1L18.4 8.9V18.8C18.4 19.74 17.64 20.5 16.7 20.5H6.4C5.46 20.5 4.7 19.74 4.7 18.8V5.3C4.7 4.36 5.46 3.6 6.4 3.6Z" {stroke(INACTIVE, 1.7)}/>
  <path d="M13.1 3.9V7.3C13.1 8.18 13.82 8.9 14.7 8.9H18.1" {stroke(INACTIVE, 1.7)}/>
  <path d="M8.2 12.3H14.4M8.2 15.3H12.5" {stroke(INACTIVE, 1.45, 0.72)}/>""",
    "a-ink-note-active.svg": f"""  <path d="M6.4 3.6H13.1L18.4 8.9V18.8C18.4 19.74 17.64 20.5 16.7 20.5H6.4C5.46 20.5 4.7 19.74 4.7 18.8V5.3C4.7 4.36 5.46 3.6 6.4 3.6Z" fill="{IVORY}" {stroke(PINE, 1.85)}/>
  <path d="M13.1 3.9V7.3C13.1 8.18 13.82 8.9 14.7 8.9H18.1" {stroke(PINE, 1.7)}/>
  <path d="M15.4 8.8H18V14.2L16.7 13.2L15.4 14.2V8.8Z" fill="{CORAL}"/>
  <path d="M8.2 12.3H13.4M8.2 15.3H11.6" {stroke(PINE, 1.5, 0.72)}/>""",
    "a-ink-my-inactive.svg": f"""  <rect x="4.8" y="4.8" width="14.4" height="14.4" rx="4.5" {stroke(INACTIVE, 1.75)}/>
  <circle cx="12" cy="10.1" r="2.6" {stroke(INACTIVE, 1.7)}/>
  <path d="M7.9 17.2C8.4 14.7 10 13.4 12 13.4C14 13.4 15.6 14.7 16.1 17.2" {stroke(INACTIVE, 1.7)}/>""",
    "a-ink-my-active.svg": f"""  <rect x="4.8" y="4.8" width="14.4" height="14.4" rx="4.5" fill="{IVORY}" {stroke(PINE, 1.85)}/>
  <circle cx="12" cy="10.1" r="2.6" fill="{PINE}"/>
  <path d="M7.9 17.2C8.4 14.7 10 13.4 12 13.4C14 13.4 15.6 14.7 16.1 17.2Z" fill="{PINE}"/>
  <circle cx="16.9" cy="7.2" r="1.25" fill="{CORAL}"/>""",
    # B. 留白：实心开卷 + 纯剪影个人
    "b-void-note-inactive.svg": f"""  <path d="M12 6.2C10.1 5 7.8 4.6 4.5 5.2V18.2C7.8 17.6 10.1 18 12 19.2C13.9 18 16.2 17.6 19.5 18.2V5.2C16.2 4.6 13.9 5 12 6.2Z" {stroke(INACTIVE, 1.8)}/>
  <path d="M12 6.2V19.2" {stroke(INACTIVE, 1.8)}/>""",
    "b-void-note-active.svg": f"""  <path d="M12 6.2C10.1 5 7.8 4.6 4.5 5.2V18.2C7.8 17.6 10.1 18 12 19.2C13.9 18 16.2 17.6 19.5 18.2V5.2C16.2 4.6 13.9 5 12 6.2Z" fill="{PINE}"/>
  <path d="M12 6.5V18.9" {stroke(IVORY, 1.35)}/>
  <circle cx="19.2" cy="4.3" r="1.2" fill="{CORAL}"/>""",
    "b-void-my-inactive.svg": f"""  <circle cx="12" cy="8.4" r="3" {stroke(INACTIVE, 1.8)}/>
  <path d="M4.8 19.5C5.4 15.2 8.2 13.1 12 13.1C15.8 13.1 18.6 15.2 19.2 19.5" {stroke(INACTIVE, 1.8)}/>""",
    "b-void-my-active.svg": f"""  <circle cx="12" cy="8.4" r="3" fill="{PINE}"/>
  <path d="M4.8 19.5C5.4 15.2 8.2 13.1 12 13.1C15.8 13.1 18.6 15.2 19.2 19.5Z" fill="{PINE}"/>
  <circle cx="19.2" cy="5" r="1.25" fill="{SAGE}"/>""",
    # C. 书签：书签形笔记 + 圆形头像
    "c-tab-note-inactive.svg": f"""  <path d="M6.4 4.4H17.6C18.8 4.4 19.8 5.4 19.8 6.6V19.2L14.1 16.5C12.8 15.9 11.2 15.9 9.9 16.5L4.2 19.2V6.6C4.2 5.4 5.2 4.4 6.4 4.4Z" {stroke(INACTIVE, 1.75)}/>
  <path d="M8 8.3H16M8 11.5H14" {stroke(INACTIVE, 1.55, 0.75)}/>""",
    "c-tab-note-active.svg": f"""  <path d="M6.4 4.4H17.6C18.8 4.4 19.8 5.4 19.8 6.6V19.2L14.1 16.5C12.8 15.9 11.2 15.9 9.9 16.5L4.2 19.2V6.6C4.2 5.4 5.2 4.4 6.4 4.4Z" fill="{INK}"/>
  <path d="M8 8.3H16M8 11.5H14" {stroke(IVORY, 1.6, 0.92)}/>
  <circle cx="16.8" cy="6.5" r="1.2" fill="{CORAL}"/>""",
    "c-tab-my-inactive.svg": f"""  <circle cx="12" cy="12" r="8.2" {stroke(INACTIVE, 1.75)}/>
  <circle cx="12" cy="10" r="2.5" {stroke(INACTIVE, 1.7)}/>
  <path d="M8 17.2C8.5 14.9 10 13.7 12 13.7C14 13.7 15.5 14.9 16 17.2" {stroke(INACTIVE, 1.7)}/>""",
    "c-tab-my-active.svg": f"""  <circle cx="12" cy="12" r="8.2" fill="{INK}"/>
  <circle cx="12" cy="10" r="2.5" fill="{IVORY}"/>
  <path d="M7.9 17.4C8.5 14.8 10 13.5 12 13.5C14 13.5 15.5 14.8 16.1 17.4Z" fill="{IVORY}"/>
  <circle cx="17.1" cy="6.8" r="1.2" fill="{CORAL}"/>""",
    # D. 手账：鼠尾草书脊笔记本 + 象牙头像卡
    "d-journal-note-inactive.svg": f"""  <rect x="5" y="3.8" width="14" height="16.4" rx="3.2" {stroke(INACTIVE, 1.8)}/>
  <path d="M8.4 4.1V19.9" {stroke(INACTIVE, 1.6, 0.58)}/>
  <path d="M11 9.3H15.7M11 12.8H14.8" {stroke(INACTIVE, 1.55, 0.78)}/>""",
    "d-journal-note-active.svg": f"""  <rect x="5" y="3.8" width="14" height="16.4" rx="3.2" fill="{IVORY}" {stroke(PINE, 1.85)}/>
  <path d="M8.4 4.2V19.8" {stroke(SAGE, 2.1)}/>
  <path d="M11 9.3H15.6M11 12.8H14.7" {stroke(PINE, 1.55, 0.78)}/>
  <path d="M15.5 3.8H18V9.8L16.75 8.9L15.5 9.8V3.8Z" fill="{CORAL}"/>""",
    "d-journal-my-inactive.svg": f"""  <rect x="4.6" y="4.6" width="14.8" height="14.8" rx="4.4" {stroke(INACTIVE, 1.75)}/>
  <circle cx="12" cy="10" r="2.7" {stroke(INACTIVE, 1.7)}/>
  <path d="M7.7 17.4C8.2 14.8 9.9 13.5 12 13.5C14.1 13.5 15.8 14.8 16.3 17.4" {stroke(INACTIVE, 1.7)}/>""",
    "d-journal-my-active.svg": f"""  <rect x="4.6" y="4.6" width="14.8" height="14.8" rx="4.4" fill="{IVORY}" {stroke(PINE, 1.85)}/>
  <circle cx="12" cy="10" r="2.7" fill="{SAGE}"/>
  <path d="M7.7 17.4C8.2 14.8 9.9 13.5 12 13.5C14.1 13.5 15.8 14.8 16.3 17.4Z" fill="{PINE}"/>
  <circle cx="16.9" cy="7" r="1.2" fill="{CORAL}"/>""",
    # E. 叠笺：两张纸页 + 纸页头像
    "e-stack-note-inactive.svg": f"""  <g transform="rotate(-6 9.8 12.6)">
    <rect x="4.4" y="5.8" width="10.8" height="13.6" rx="3" {stroke(INACTIVE, 1.55, 0.55)}/>
  </g>
  <rect x="8" y="4.3" width="11.4" height="15.6" rx="3.2" {stroke(INACTIVE, 1.8)}/>
  <path d="M10.6 9.6H15.6M10.6 12.8H14.2" {stroke(INACTIVE, 1.45, 0.72)}/>""",
    "e-stack-note-active.svg": f"""  <g transform="rotate(-6 9.8 12.6)">
    <rect x="4.4" y="5.8" width="10.8" height="13.6" rx="3" fill="{SAGE}"/>
  </g>
  <rect x="8" y="4.3" width="11.4" height="15.6" rx="3.2" fill="{IVORY}" {stroke(PINE, 1.75)}/>
  <rect x="15.3" y="4.3" width="3" height="6.2" rx="1.2" fill="{CORAL}"/>
  <path d="M10.6 9.6H15.1M10.6 12.8H13.8" {stroke(PINE, 1.45, 0.72)}/>""",
    "e-stack-my-inactive.svg": f"""  <g transform="rotate(-6 9.8 12.6)">
    <rect x="4.4" y="5.6" width="12.5" height="14" rx="3.6" {stroke(INACTIVE, 1.55, 0.55)}/>
  </g>
  <rect x="7.2" y="4.8" width="12" height="14.4" rx="3.8" {stroke(INACTIVE, 1.8)}/>
  <circle cx="13.2" cy="10.3" r="2.2" {stroke(INACTIVE, 1.6)}/>
  <path d="M9.5 16.6C9.9 14.6 11.3 13.5 13.2 13.5C15.1 13.5 16.5 14.6 16.9 16.6" {stroke(INACTIVE, 1.6)}/>""",
    "e-stack-my-active.svg": f"""  <g transform="rotate(-6 9.8 12.6)">
    <rect x="4.4" y="5.6" width="12.5" height="14" rx="3.6" fill="{SAGE}"/>
  </g>
  <rect x="7.2" y="4.8" width="12" height="14.4" rx="3.8" fill="{IVORY}" {stroke(PINE, 1.75)}/>
  <circle cx="13.2" cy="10.3" r="2.2" fill="{PINE}"/>
  <path d="M9.5 16.6C9.9 14.6 11.3 13.5 13.2 13.5C15.1 13.5 16.5 14.6 16.9 16.6Z" fill="{PINE}"/>
  <circle cx="17.4" cy="7.1" r="1.15" fill="{CORAL}"/>""",
    # F. 墨块：选中为实心墨方
    "f-block-note-inactive.svg": f"""  <rect x="4.5" y="4.5" width="15" height="15" rx="4.4" {stroke(INACTIVE, 1.75)}/>
  <path d="M8.2 7.8H12.3L15.1 10.6V16.3H8.2V7.8Z" {stroke(INACTIVE, 1.5, 0.86)}/>
  <path d="M12.3 7.8V10.6H15.1" {stroke(INACTIVE, 1.35, 0.74)}/>""",
    "f-block-note-active.svg": f"""  <rect x="3.8" y="3.8" width="16.4" height="16.4" rx="4.8" fill="{INK}"/>
  <path d="M8.2 7.5H12.5L15.8 10.8V16.8H8.2V7.5Z" fill="{IVORY}"/>
  <path d="M12.5 7.5V10.8H15.8" {stroke(INK, 1.2)}/>
  <path d="M10.2 12.8H13.9" {stroke(CORAL, 1.7)}/>""",
    "f-block-my-inactive.svg": f"""  <rect x="4.5" y="4.5" width="15" height="15" rx="4.4" {stroke(INACTIVE, 1.75)}/>
  <circle cx="12" cy="10" r="2.6" {stroke(INACTIVE, 1.65)}/>
  <path d="M7.8 17.3C8.3 14.7 10 13.5 12 13.5C14 13.5 15.7 14.7 16.2 17.3" {stroke(INACTIVE, 1.65)}/>""",
    "f-block-my-active.svg": f"""  <rect x="3.8" y="3.8" width="16.4" height="16.4" rx="4.8" fill="{INK}"/>
  <circle cx="12" cy="10" r="2.6" fill="{IVORY}"/>
  <path d="M7.8 17.3C8.3 14.7 10 13.5 12 13.5C14 13.5 15.7 14.7 16.2 17.3Z" fill="{IVORY}"/>
  <circle cx="17.2" cy="7.1" r="1.2" fill="{SAGE}"/>""",
}


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for filename, body in ICONS.items():
        (OUT / filename).write_text(svg(body), encoding="utf-8")
        print(OUT / filename)


if __name__ == "__main__":
    main()
