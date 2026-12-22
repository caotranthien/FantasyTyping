import os
import sys
import numpy as np
from PIL import Image

sys.path.insert(0, r"d:\SourceCode\FantasyTyping\fantasy-typing\tools")
from process_assets import remove_magenta, find_row_bounds, slice_row_by_count

SRC_DIR = r"C:\Users\NeihtNart\Downloads\Image_2"
PROJ_DIR = r"d:\SourceCode\FantasyTyping\fantasy-typing"
UI_DIR = os.path.join(PROJ_DIR, "assets", "sprites", "ui")
os.makedirs(UI_DIR, exist_ok=True)


def save_tight(rgba: Image.Image, out_name: str, max_w: int = 0, max_h: int = 0):
    bb = rgba.getbbox()
    if bb:
        rgba = rgba.crop(bb)
    if max_w > 0 or max_h > 0:
        w, h = rgba.size
        sw = max_w / w if max_w > 0 else 999.0
        sh = max_h / h if max_h > 0 else 999.0
        sc = min(sw, sh)
        if sc < 1.0:
            nw = max(1, int(round(w * sc)))
            nh = max(1, int(round(h * sc)))
            rgba = rgba.resize((nw, nh), Image.NEAREST)
    out_path = os.path.join(UI_DIR, out_name)
    rgba.save(out_path)
    print(f"  Saved ui/{out_name} -> {rgba.size}")


def main():
    print("--- Processing Title Background ---")
    bg = Image.open(os.path.join(SRC_DIR, "bg_title_screen.webp")).convert("RGB")
    bg = bg.resize((360, 640), Image.NEAREST)
    bg.save(os.path.join(UI_DIR, "bg_title_screen.png"))
    print(f"  Saved ui/bg_title_screen.png -> {bg.size}")

    print("--- Processing Logo ---")
    logo = remove_magenta(Image.open(os.path.join(SRC_DIR, "ui_game_logo.webp")))
    save_tight(logo, "ui_game_logo.png", max_w=296, max_h=176)

    print("--- Processing Panels & Frames ---")
    login_panel = remove_magenta(Image.open(os.path.join(SRC_DIR, "ui_login_panel.webp")))
    save_tight(login_panel, "ui_login_panel.png", max_w=330, max_h=520)

    input_frame = remove_magenta(Image.open(os.path.join(SRC_DIR, "ui_input_frame.webp")))
    save_tight(input_frame, "ui_input_frame.png", max_w=300, max_h=60)

    pedestal = remove_magenta(Image.open(os.path.join(SRC_DIR, "ui_hero_pedestal.webp")))
    save_tight(pedestal, "ui_hero_pedestal.png", max_w=240, max_h=240)

    lb_frame = remove_magenta(Image.open(os.path.join(SRC_DIR, "ui_leaderboard_frame.webp")))
    save_tight(lb_frame, "ui_leaderboard_frame.png", max_w=330, max_h=460)

    print("--- Processing 4 RPG Buttons ---")
    btns = remove_magenta(Image.open(os.path.join(SRC_DIR, "ui_buttons_pack.webp")))
    b_rows = find_row_bounds(btns, min_gap=16, min_px=20)
    print(f"  Button rows detected: {len(b_rows)}")
    names = ["btn_gold.png", "btn_green.png", "btn_purple.png", "btn_slate.png"]
    for i, nm in enumerate(names):
        if i < len(b_rows):
            y0, y1 = b_rows[i]
            crop = btns.crop((0, y0, btns.width, y1))
            save_tight(crop, nm, max_w=280, max_h=80)

    print("--- Processing 5 Class Emblems ---")
    embs = remove_magenta(Image.open(os.path.join(SRC_DIR, "ui_class_emblems.webp")))
    er = find_row_bounds(embs, min_gap=16, min_px=10)
    if er:
        icons = slice_row_by_count(embs, er[0][0], er[0][1], 5, use_full_width=True, search_pad=18)
        cls_names = ["mage", "assassin", "knight", "ranger", "necromancer"]
        for i, cname in enumerate(cls_names):
            if i < len(icons):
                ic = icons[i]
                sc = min(28.0 / max(1, ic.width), 28.0 / max(1, ic.height))
                ric = ic.resize((max(1, int(round(ic.width * sc))), max(1, int(round(ic.height * sc)))), Image.NEAREST)
                canvas = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
                canvas.paste(ric, ((32 - ric.width) // 2, (32 - ric.height) // 2), ric)
                canvas.save(os.path.join(UI_DIR, f"emblem_{cname}.png"))
                print(f"  Saved ui/emblem_{cname}.png -> (32, 32)")

    print("ALL UI ASSETS PROCESSED!")


if __name__ == "__main__":
    main()
