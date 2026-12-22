import os
import sys
import numpy as np
from PIL import Image

sys.path.insert(0, r"d:\SourceCode\FantasyTyping\fantasy-typing\tools")
from process_assets import remove_magenta, find_row_bounds, slice_row_by_count

SRC_DIR = r"C:\Users\NeihtNart\Downloads\Image_4"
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
            rgba = rgba.resize((max(1, int(round(w * sc))), max(1, int(round(h * sc)))), Image.NEAREST)
    rgba.save(os.path.join(UI_DIR, out_name))
    print(f"  Saved ui/{out_name} -> {rgba.size}")


def remove_soft_pink_glow(img: Image.Image) -> Image.Image:
    """Clean magenta background & pale pink halo around glowing golden battle button."""
    rgba = img.convert("RGBA")
    arr = np.array(rgba, dtype=np.int16)
    r, g, b = arr[:, :, 0], arr[:, :, 1], arr[:, :, 2]
    # Remove magenta & strong pink outer bleed while keeping warm orange/gold aura
    is_mag = (r > 150) & (b > 95) & ((b - g) > 18) & ((r - g) > 40)
    h, w = r.shape
    yy, xx = np.mgrid[0:h, 0:w]
    in_br = (xx > int(w * 0.72)) & (yy > int(h * 0.80))
    is_sparkle = in_br & (r > 180) & (b > 180) & ((r - g) > 20) & ((b - g) > 20)
    arr[is_mag | is_sparkle, 3] = 0
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")


def save_icon_fit(img: Image.Image, out_name: str, size: int):
    bb = img.getbbox()
    if bb:
        img = img.crop(bb)
    sc = min((size - 2) / max(1, img.width), (size - 2) / max(1, img.height))
    nw = max(1, int(round(img.width * sc)))
    nh = max(1, int(round(img.height * sc)))
    ri = img.resize((nw, nh), Image.NEAREST)
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    canvas.paste(ri, ((size - nw) // 2, (size - nh) // 2), ri)
    canvas.save(os.path.join(UI_DIR, out_name))
    print(f"  Saved ui/{out_name} -> ({size}, {size})")


def main():
    print("--- Courtyard Background ---")
    bg = Image.open(os.path.join(SRC_DIR, "exact_bg_courtyard.webp")).convert("RGB")
    bg.resize((360, 640), Image.NEAREST).save(os.path.join(UI_DIR, "exact_bg_courtyard.png"))
    print("  Saved ui/exact_bg_courtyard.png -> (360, 640)")

    print("--- Header Bar (ONLY first row!) ---")
    hdr = remove_magenta(Image.open(os.path.join(SRC_DIR, "exact_header_bar.webp")))
    hr = find_row_bounds(hdr, min_gap=20, min_px=20)
    print(f"  Header rows detected: {len(hr)}")
    if hr:
        y0, y1 = hr[0]
        save_tight(hdr.crop((0, y0, hdr.width, y1)), "exact_header_bar.png", max_w=360, max_h=80)

    print("--- Dais, Stage Pill, Battle Btn, Tab Slots, Rail Frame ---")
    save_tight(remove_magenta(Image.open(os.path.join(SRC_DIR, "exact_dais_pedestal.webp"))), "exact_dais_pedestal.png", max_w=260, max_h=220)
    save_tight(remove_magenta(Image.open(os.path.join(SRC_DIR, "exact_stage_pill.webp"))), "exact_stage_pill.png", max_w=320, max_h=80)
    save_tight(remove_soft_pink_glow(Image.open(os.path.join(SRC_DIR, "exact_battle_btn.webp"))), "exact_battle_btn.png", max_w=300, max_h=120)
    save_tight(remove_magenta(Image.open(os.path.join(SRC_DIR, "exact_tab_slot_wood.webp"))), "exact_tab_slot_wood.png", max_w=120, max_h=120)
    save_tight(remove_magenta(Image.open(os.path.join(SRC_DIR, "exact_tab_slot_gold.webp"))), "exact_tab_slot_gold.png", max_w=120, max_h=120)
    save_tight(remove_magenta(Image.open(os.path.join(SRC_DIR, "exact_rail_frame.webp"))), "exact_rail_frame.png", max_w=96, max_h=96)

    print("--- 5 Bottom Tab Icons ---")
    bi = remove_magenta(Image.open(os.path.join(SRC_DIR, "exact_bottom_icons.webp")))
    br = find_row_bounds(bi, min_gap=16, min_px=10)
    icons = slice_row_by_count(bi, br[0][0], br[0][1], 5, use_full_width=True, search_pad=18)
    for ic, nm in zip(icons, ["exact_tab_hero.png", "exact_tab_bag.png", "exact_tab_lobby.png", "exact_tab_forge.png", "exact_tab_shop.png"]):
        save_icon_fit(ic, nm, 44)

    print("ALL EXACT LOBBY PARTS PROCESSED!")


if __name__ == "__main__":
    main()
