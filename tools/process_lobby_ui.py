import os
import sys
from PIL import Image

sys.path.insert(0, r"d:\SourceCode\FantasyTyping\fantasy-typing\tools")
from process_assets import remove_magenta, find_row_bounds, slice_row_by_count, pack_strip

SRC_DIR = r"C:\Users\NeihtNart\Downloads\tải xuống (2)"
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
    out = os.path.join(UI_DIR, out_name)
    rgba.save(out)
    print(f"  Saved ui/{out_name} -> {rgba.size}")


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
    bg = Image.open(os.path.join(SRC_DIR, "Pixel_art_castle_courtyard_lobby_dea21fda.png")).convert("RGB")
    bg.resize((360, 640), Image.NEAREST).save(os.path.join(UI_DIR, "bg_lobby_courtyard.png"))
    print("  Saved ui/bg_lobby_courtyard.png -> (360, 640)")

    print("--- Top Bar, Bottom Nav Bar, Stage Banner ---")
    save_tight(remove_magenta(Image.open(os.path.join(SRC_DIR, "Pixel_art_fantasy_UI_frame_c802d675.png"))), "ui_top_bar.png", max_w=360, max_h=80)
    save_tight(remove_magenta(Image.open(os.path.join(SRC_DIR, "Pixel_art_RPG_navigation_bar_e489d0cf.png"))), "ui_bottom_nav_bar.png", max_w=360, max_h=84)
    save_tight(remove_magenta(Image.open(os.path.join(SRC_DIR, "Pixel_art_fantasy_RPG_banner_c53b8fb8.png"))), "ui_stage_banner.png", max_w=320, max_h=120)

    print("--- Currency Icons (4) ---")
    curr = remove_magenta(Image.open(os.path.join(SRC_DIR, "Pixel_art_RPG_icon_pack_e3e9ff90.png")))
    cr = find_row_bounds(curr, min_gap=16, min_px=10)
    c_icons = slice_row_by_count(curr, cr[0][0], cr[0][1], 4, use_full_width=True, search_pad=18)
    for ic, nm in zip(c_icons, ["icon_coin.png", "icon_gem.png", "icon_mail.png", "icon_badge_alert.png"]):
        save_icon_fit(ic, nm, 24)

    print("--- Tab Icons (6) ---")
    tabs = remove_magenta(Image.open(os.path.join(SRC_DIR, "Pixel_art_RPG_icon_pack_e4547cb6.png")))
    tr = find_row_bounds(tabs, min_gap=16, min_px=10)
    t_icons = slice_row_by_count(tabs, tr[0][0], tr[0][1], 6, use_full_width=True, search_pad=18)
    for ic, nm in zip(t_icons, ["tab_hero.png", "tab_bag.png", "tab_lobby.png", "tab_forge.png", "tab_shop.png", "tab_gear.png"]):
        save_icon_fit(ic, nm, 32)

    print("--- Rail Framed Icons (4x2 grid) ---")
    rails = remove_magenta(Image.open(os.path.join(SRC_DIR, "Pixel_art_RPG_menu_icons_e310f086.png")))
    rr = find_row_bounds(rails, min_gap=16, min_px=20)
    print(f"  Rail rows detected: {len(rr)}")
    pick = [
        (0, 0, "rail_quest.png"),
        (0, 1, "rail_checkin.png"),
        (1, 1, "rail_afk.png"),
        (2, 0, "rail_rank.png"),
        (2, 1, "rail_pvp.png"),
        (3, 1, "rail_tower.png"),
    ]
    for r_idx, c_idx, nm in pick:
        if r_idx < len(rr):
            cols = slice_row_by_count(rails, rr[r_idx][0], rr[r_idx][1], 2, use_full_width=True, search_pad=30)
            if c_idx < len(cols):
                save_icon_fit(cols[c_idx], nm, 52)

    print("--- Gacha Chest Opening Sheet (4 frames) ---")
    chest = remove_magenta(Image.open(os.path.join(SRC_DIR, "Treasure_chest_opening_pixel_ani…_a532f690.png")))
    chr_rows = find_row_bounds(chest, min_gap=16, min_px=10)
    ch_frames = slice_row_by_count(chest, chr_rows[0][0], chr_rows[0][1], 4, use_full_width=True, search_pad=26)
    pack_strip(ch_frames, os.path.join(UI_DIR, "gacha_chest_sheet.png"), 72, 72, align="bottom", pad=4)

    print("ALL LOBBY UI ASSETS PROCESSED!")


if __name__ == "__main__":
    main()
