import os
import sys
import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from process_assets import remove_magenta, find_row_bounds, slice_row_by_count, pack_strip

SRC_DIR = r"C:\Users\NeihtNart\Downloads\Goi_B"
PROJ_DIR = r"d:\SourceCode\FantasyTyping\fantasy-typing"
SPRITE_DIR = os.path.join(PROJ_DIR, "assets", "sprites")
GEAR_DIR = os.path.join(SPRITE_DIR, "gear")
WEAPON_DIR = os.path.join(SPRITE_DIR, "weapons")
VFX_DIR = os.path.join(SPRITE_DIR, "vfx")
RUNE_DIR = os.path.join(SPRITE_DIR, "runes")


def ensure_dirs():
    for d in [GEAR_DIR, WEAPON_DIR, VFX_DIR, RUNE_DIR]:
        os.makedirs(d, exist_ok=True)


def clean_magenta(path: str) -> Image.Image:
    im = Image.open(path).convert("RGBA")
    return remove_magenta(im)


def slice_grid(rgba: Image.Image, expected_rows: int, cols: int, search_pad: int = 16):
    rows = find_row_bounds(rgba, min_gap=10, min_len=16, min_px=6)
    if len(rows) > expected_rows:
        # Keep the expected_rows tallest bands (drops any stray corner sparkle)
        rows = sorted(sorted(rows, key=lambda r: r[1] - r[0], reverse=True)[:expected_rows], key=lambda r: r[0])
    out = []
    for (y0, y1) in rows:
        frames = slice_row_by_count(rgba, y0, y1, cols, use_full_width=True, search_pad=search_pad)
        out.append(frames)
    return out


def main():
    ensure_dirs()
    total = 0

    # 1. 5 Class Gear Sets (3 rows: helmet, armor, boots x 5 tiers)
    slots = ["helmet", "armor", "boots"]
    for cls in ["mage", "assassin", "knight", "ranger", "necromancer"]:
        p = os.path.join(SRC_DIR, f"gear_set_{cls}.webp")
        rgba = clean_magenta(p)
        grid = slice_grid(rgba, 3, 5, search_pad=14)
        print(f"--- Gear Set: {cls} ({len(grid)} rows) ---")
        for r_idx, slot in enumerate(slots):
            if r_idx < len(grid):
                for t_idx, frame in enumerate(grid[r_idx]):
                    out_p = os.path.join(GEAR_DIR, f"{cls}_{slot}_t{t_idx + 1}.png")
                    pack_strip([frame], out_p, 48, 48, align="center", pad=4)
                    total += 1

    # 2. Accessories (2 rows: ring, amulet x 5 tiers)
    acc = clean_magenta(os.path.join(SRC_DIR, "icon_accessories_t1_t5.webp"))
    acc_grid = slice_grid(acc, 2, 5, search_pad=14)
    print(f"--- Accessories ({len(acc_grid)} rows) ---")
    for r_idx, slot in enumerate(["ring", "amulet"]):
        if r_idx < len(acc_grid):
            for t_idx, frame in enumerate(acc_grid[r_idx]):
                out_p = os.path.join(GEAR_DIR, f"{slot}_t{t_idx + 1}.png")
                pack_strip([frame], out_p, 48, 48, align="center", pad=4)
                total += 1

    # 3. Missing Weapons (3 rows: dagger, bow, scythe x 5 tiers)
    wpn = clean_magenta(os.path.join(SRC_DIR, "weapons_missing_t1_t5.webp"))
    wpn_grid = slice_grid(wpn, 3, 5, search_pad=14)
    print(f"--- Missing Weapons ({len(wpn_grid)} rows) ---")
    for r_idx, wtype in enumerate(["dagger", "bow", "scythe"]):
        if r_idx < len(wpn_grid):
            for t_idx, frame in enumerate(wpn_grid[r_idx]):
                out_p = os.path.join(WEAPON_DIR, f"{wtype}_t{t_idx + 1}.png")
                pack_strip([frame], out_p, 48, 72, align="bottom", pad=4)
                total += 1

    # 4. Runes (1 row x 6 stones)
    runes = clean_magenta(os.path.join(SRC_DIR, "icon_runes_pack.webp"))
    r_rows = find_row_bounds(runes, min_gap=10, min_len=16, min_px=6)
    r_rows = sorted(r_rows, key=lambda r: r[1] - r[0], reverse=True)[:1]
    r_frames = slice_row_by_count(runes, r_rows[0][0], r_rows[0][1], 6, use_full_width=True, search_pad=12)
    print(f"--- Runes ({len(r_frames)} stones) ---")
    rune_names = ["fire", "frost", "lightning", "poison", "holy", "void"]
    for idx, rname in enumerate(rune_names):
        if idx < len(r_frames):
            out_p = os.path.join(RUNE_DIR, f"rune_{rname}.png")
            pack_strip([r_frames[idx]], out_p, 32, 32, align="center", pad=2)
            total += 1

    # 5. Pixel Auras (6 rows total: row 0..1 frost, row 2..3 fire, row 4..5 holy)
    aura = clean_magenta(os.path.join(SRC_DIR, "aura_t2_t4_sheets.webp"))
    a_rows = find_row_bounds(aura, min_gap=6, min_len=14, min_px=5)
    print(f"--- Auras ({len(a_rows)} rows detected: {a_rows}) ---")
    if len(a_rows) >= 6:
        # Frost: take the 3 full-size looping frames on row 1 (+ large right frame from row 0)
        f_row1 = slice_row_by_count(aura, a_rows[1][0], a_rows[1][1], 3, use_full_width=True, search_pad=16)
        pack_strip(f_row1, os.path.join(VFX_DIR, "aura_t2_frost.png"), 64, 48, align="bottom", pad=4)
        total += 1

        # Fire: 3 frames row 2 + 3 frames row 3 = 6 frames
        fire_frames = (
            slice_row_by_count(aura, a_rows[2][0], a_rows[2][1], 3, use_full_width=True, search_pad=16)
            + slice_row_by_count(aura, a_rows[3][0], a_rows[3][1], 3, use_full_width=True, search_pad=16)
        )
        pack_strip(fire_frames, os.path.join(VFX_DIR, "aura_t3_fire.png"), 64, 48, align="bottom", pad=4)
        total += 1

        # Holy: 3 frames row 4 + 3 frames row 5 = 6 frames
        holy_frames = (
            slice_row_by_count(aura, a_rows[4][0], a_rows[4][1], 3, use_full_width=True, search_pad=16)
            + slice_row_by_count(aura, a_rows[5][0], a_rows[5][1], 3, use_full_width=True, search_pad=16)
        )
        pack_strip(holy_frames, os.path.join(VFX_DIR, "aura_t4_holy.png"), 64, 48, align="bottom", pad=4)
        total += 1

    print(f"\nDONE! Generated {total} clean PNG files from Goi_B.")


if __name__ == "__main__":
    main()
