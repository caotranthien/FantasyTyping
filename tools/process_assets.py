import os
import glob
import json
import shutil
import numpy as np
from PIL import Image

SRC_DIR = r"C:\Users\NeihtNart\Downloads\Tháng 12 22 - 11_37"
PROJ_DIR = r"d:\SourceCode\FantasyTyping\fantasy-typing"
RAW_DIR = os.path.join(PROJ_DIR, "assets", "raw")
SPRITE_DIR = os.path.join(PROJ_DIR, "assets", "sprites")

FILE_MAP = {
    "Hooded_mage": "hero_mage_sheet.png",
    "Pixel_art_fantasy_assassin": "hero_assassin_sheet.png",
    "Fantasy_knight": "hero_knight_sheet.png",
    "Pixel_art_forest_elf": "hero_ranger_sheet.png",
    "Necromancer": "hero_necromancer_sheet.png",
    "Wizard_staff_evolution": "weapon_staff_evolution.png",
    "Pixel_sword_evolution": "weapon_sword_evolution.png",
    "Pixel_art_aura": "vfx_mythic_aura_sheet.png",
    "Pixel_art_green_slime": "enemy_slime_sheet.png",
    "Goblin_warrior": "enemy_goblin_sheet.png",
    "Undead_skeleton_archer": "enemy_skeleton_archer_sheet.png",
    "Demon_Lord": "boss_demon_lord_sheet.png",
    "Pixel_fire_and_explosion": "vfx_fireball_sheet.png",
    "Lightning_bolt": "vfx_chain_lightning_sheet.png",
    "Frost_nova": "vfx_frost_nova_sheet.png",
    "Meteor_crashing": "vfx_meteor_storm_sheet.png",
    "Pixel_art_forging": "vfx_forge_burst_sheet.png",
    "Fire_spirit": "pet_ember_spirit_sheet.png",
    "Pixel_art_fantasy_owl": "pet_frost_owl_sheet.png",
    "Pixel_art_fantasy_forest": "bg_0_moonlit_forest.png",
    "Fantasy_RPG_pixel_art_background": "bg_1_ancient_ruins.png",
    "Castle_battlements": "bg_2_castle_gate.png",
    "Volcanic_cavern": "bg_3_volcanic_cavern.png",
    "Pixel_art_snowy_mountain": "bg_4_frozen_peaks.png",
    "Blacksmith_anvil": "prop_forge_anvil_sheet.png",
    "Pixel_art_RPG_item_grid": "ui_item_icons_pack.png",
    "Pixel_art_mobile_UI_kit": "ui_keyboard_kit.png",
}


def ensure_dirs():
    for sub in ["", "backgrounds", "heroes", "weapons", "pets", "enemies", "vfx"]:
        os.makedirs(os.path.join(SPRITE_DIR, sub), exist_ok=True)
    os.makedirs(RAW_DIR, exist_ok=True)


def copy_raw_files():
    copied = {}
    for path in glob.glob(os.path.join(SRC_DIR, "*.png")):
        fname = os.path.basename(path)
        for prefix, std_name in FILE_MAP.items():
            if fname.startswith(prefix):
                dst = os.path.join(RAW_DIR, std_name)
                if not os.path.exists(dst):
                    shutil.copy2(path, dst)
                copied[std_name] = dst
                break
    return copied


def remove_magenta(img: Image.Image) -> Image.Image:
    rgba = img.convert("RGBA")
    arr = np.array(rgba, dtype=np.int16)
    r, g, b = arr[:, :, 0], arr[:, :, 1], arr[:, :, 2]
    is_mag = (r > 165) & (b > 165) & (g < 120) & ((r - g) > 55) & ((b - g) > 55)
    h, w = r.shape
    yy, xx = np.mgrid[0:h, 0:w]
    in_br = (xx > int(w * 0.72)) & (yy > int(h * 0.80))
    is_sparkle = in_br & (r > 180) & (b > 180) & ((r - g) > 20) & ((b - g) > 20)
    arr[is_mag | is_sparkle, 3] = 0
    alpha = arr[:, :, 3]
    edge = (alpha > 0) & (r > 150) & (b > 150) & (g < 130) & ((r + b) > 2 * g + 90)
    arr[edge, 3] = 0
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")


def remove_black(img: Image.Image, remove_white_line: bool = False) -> Image.Image:
    rgba = img.convert("RGBA")
    arr = np.array(rgba, dtype=np.int16)
    r, g, b = arr[:, :, 0], arr[:, :, 1], arr[:, :, 2]
    if remove_white_line:
        row_mean = arr[:, :, :3].mean(axis=(1, 2))
        white_rows = np.where(row_mean > 220)[0]
        for wr in white_rows:
            arr[max(0, wr - 4):min(arr.shape[0], wr + 5), :, 3] = 0
            r[max(0, wr - 4):min(arr.shape[0], wr + 5), :] = 0
            g[max(0, wr - 4):min(arr.shape[0], wr + 5), :] = 0
            b[max(0, wr - 4):min(arr.shape[0], wr + 5), :] = 0
    lum = np.maximum(np.maximum(r, g), b)
    h, w = r.shape
    yy, xx = np.mgrid[0:h, 0:w]
    in_br = (xx > int(w * 0.72)) & (yy > int(h * 0.84))
    is_gray_sparkle = in_br & (np.abs(r - g) < 18) & (np.abs(g - b) < 18) & (lum > 35) & (lum < 150)
    arr[is_gray_sparkle, 3] = 0
    arr[lum < 18, 3] = 0
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")


def find_segments(proj: np.ndarray, min_gap: int = 8, min_len: int = 12):
    active = proj > 0
    segs = []
    start = None
    gap = 0
    for i, val in enumerate(active):
        if val:
            if start is None:
                start = i
            gap = 0
        else:
            if start is not None:
                gap += 1
                if gap >= min_gap:
                    end = i - gap + 1
                    if end - start >= min_len:
                        segs.append((start, end))
                    start = None
                    gap = 0
    if start is not None:
        end = len(active)
        if end - start >= min_len:
            segs.append((start, end))
    return segs


def find_row_bounds(rgba: Image.Image, min_gap: int = 18, min_len: int = 20, min_px: int = 12):
    alpha = np.array(rgba)[:, :, 3] > 0
    row_proj = alpha.sum(axis=1)
    row_proj = np.where(row_proj >= min_px, row_proj, 0)
    return find_segments(row_proj, min_gap=min_gap, min_len=min_len)


def slice_row_by_count(rgba: Image.Image, y0: int, y1: int, count: int, use_full_width: bool = False, search_pad: int = 28):
    """Split a horizontal row into exactly `count` frames using projection valleys."""
    sub = rgba.crop((0, y0, rgba.width, y1))
    alpha = np.array(sub)[:, :, 3] > 0
    col_proj = alpha.sum(axis=0)
    if use_full_width:
        x_start, x_end = 0, rgba.width
    else:
        nz = np.where(col_proj > 0)[0]
        if len(nz) == 0:
            return []
        x_start = int(nz[0])
        x_end = int(nz[-1]) + 1

    span = x_end - x_start
    cuts = [x_start]
    for k in range(1, count):
        est = x_start + int(round(span * k / count))
        lo = max(cuts[-1] + 8, est - search_pad)
        hi = min(x_end - 8, est + search_pad)
        if lo < hi:
            valley_rel = int(np.argmin(col_proj[lo:hi]))
            cuts.append(lo + valley_rel)
        else:
            cuts.append(est)
    cuts.append(x_end)

    frames = []
    for i in range(count):
        crop = sub.crop((cuts[i], 0, cuts[i + 1], sub.height))
        bbox = crop.getbbox()
        if bbox:
            frames.append(crop.crop(bbox))
    return frames


def slice_grid_cells(rgba: Image.Image, cols: int, rows: int, coords, flip_h: bool = False):
    w, h = rgba.size
    cw = w / cols
    ch = h / rows
    frames = []
    for (r, c) in coords:
        x0 = int(round(c * cw)) + 10
        x1 = int(round((c + 1) * cw)) - 10
        y0 = int(round(r * ch)) + 10
        y1 = int(round((r + 1) * ch)) - 10
        cell = rgba.crop((x0, y0, x1, y1))
        bbox = cell.getbbox()
        if bbox:
            crop = cell.crop(bbox)
            if flip_h:
                crop = crop.transpose(Image.FLIP_LEFT_RIGHT)
            frames.append(crop)
    return frames


def pack_strip(frames, out_path, frame_w, frame_h, align="bottom", flip_h=False, pad=4):
    if not frames:
        print(f"  [WARN] No frames for {out_path}")
        return 0
    max_w = max(f.width for f in frames)
    max_h = max(f.height for f in frames)
    scale = min((frame_w - pad) / max(1, max_w), (frame_h - pad) / max(1, max_h))
    strip = Image.new("RGBA", (frame_w * len(frames), frame_h), (0, 0, 0, 0))
    for i, f in enumerate(frames):
        if flip_h:
            f = f.transpose(Image.FLIP_LEFT_RIGHT)
        nw = max(1, int(round(f.width * scale)))
        nh = max(1, int(round(f.height * scale)))
        rf = f.resize((nw, nh), Image.NEAREST)
        dx = i * frame_w + (frame_w - nw) // 2
        if align == "bottom":
            dy = frame_h - nh - 2
        else:
            dy = (frame_h - nh) // 2
        strip.paste(rf, (dx, dy), rf)
    strip.save(out_path)
    print(f"  Saved {os.path.relpath(out_path, PROJ_DIR)} -> {len(frames)} frames ({frame_w}x{frame_h})")
    return len(frames)


def main():
    ensure_dirs()
    copied = copy_raw_files()
    meta = {}

    print("--- Hero: Mage ---")
    mage = remove_magenta(Image.open(copied["hero_mage_sheet.png"]))
    mr = find_row_bounds(mage, min_gap=18, min_px=15)
    meta["mage_idle"] = pack_strip(slice_row_by_count(mage, mr[0][0], mr[0][1], 4), os.path.join(SPRITE_DIR, "heroes", "mage_idle.png"), 64, 64)
    meta["mage_attack"] = pack_strip(slice_row_by_count(mage, mr[1][0], mr[1][1], 6), os.path.join(SPRITE_DIR, "heroes", "mage_attack.png"), 64, 64)

    print("--- Weapons: Staff T1..T5 ---")
    staff = remove_magenta(Image.open(copied["weapon_staff_evolution.png"]))
    sr = find_row_bounds(staff, min_gap=30, min_px=10)
    # Custom proportional cuts so Tier 5's wide wings stay completely intact
    sw = staff.width
    s_cuts = [0, int(sw * 0.19), int(sw * 0.39), int(sw * 0.56), int(sw * 0.74), sw]
    staves = []
    sub_s = staff.crop((0, sr[0][0], sw, sr[0][1]))
    for idx in range(5):
        crop = sub_s.crop((s_cuts[idx], 0, s_cuts[idx + 1], sub_s.height))
        bb = crop.getbbox()
        if bb:
            staves.append(crop.crop(bb))
    for idx, st in enumerate(staves):
        pack_strip([st], os.path.join(SPRITE_DIR, "weapons", f"staff_t{idx + 1}.png"), 48, 72, align="bottom", pad=2)
    meta["staff_tiers"] = len(staves)

    print("--- Pet: Ember Spirit ---")
    pet = remove_magenta(Image.open(copied["pet_ember_spirit_sheet.png"]))
    pr = find_row_bounds(pet, min_gap=16, min_px=10)
    meta["ember_idle"] = pack_strip(slice_row_by_count(pet, pr[0][0], pr[0][1], 4), os.path.join(SPRITE_DIR, "pets", "ember_idle.png"), 32, 32, align="center")

    print("--- Enemy: Slime ---")
    slime = remove_magenta(Image.open(copied["enemy_slime_sheet.png"]))
    slr = find_row_bounds(slime, min_gap=18, min_px=8)
    s_idle = slice_row_by_count(slime, slr[0][0], slr[0][1], 4)
    s_atk = slice_row_by_count(slime, slr[1][0], slr[1][1], 4) + slice_row_by_count(slime, slr[2][0], slr[2][1], 3)
    s_die = slice_row_by_count(slime, slr[3][0], slr[3][1], 3) + slice_row_by_count(slime, slr[4][0], slr[4][1], 3)
    meta["slime_idle"] = pack_strip(s_idle, os.path.join(SPRITE_DIR, "enemies", "slime_idle.png"), 56, 56)
    meta["slime_attack"] = pack_strip(s_atk, os.path.join(SPRITE_DIR, "enemies", "slime_attack.png"), 56, 56)
    meta["slime_die"] = pack_strip(s_die, os.path.join(SPRITE_DIR, "enemies", "slime_die.png"), 56, 56)

    print("--- Enemy: Goblin (exact 4x6 grid, flipped left) ---")
    gob = remove_magenta(Image.open(copied["enemy_goblin_sheet.png"]))
    g_idle = slice_grid_cells(gob, 4, 6, [(0, 0), (0, 1), (0, 2), (0, 3)], flip_h=True)
    g_atk = slice_grid_cells(gob, 4, 6, [(2, 0), (2, 1), (2, 2), (2, 3), (3, 0), (3, 1), (3, 2)], flip_h=True)
    g_die = slice_grid_cells(gob, 4, 6, [(4, 0), (4, 1), (4, 2), (4, 3), (5, 0), (5, 1)], flip_h=True)
    meta["goblin_idle"] = pack_strip(g_idle, os.path.join(SPRITE_DIR, "enemies", "goblin_idle.png"), 64, 64)
    meta["goblin_attack"] = pack_strip(g_atk, os.path.join(SPRITE_DIR, "enemies", "goblin_attack.png"), 64, 64)
    meta["goblin_die"] = pack_strip(g_die, os.path.join(SPRITE_DIR, "enemies", "goblin_die.png"), 64, 64)

    print("--- Enemy: Skeleton Archer (flipped left) ---")
    sk = remove_magenta(Image.open(copied["enemy_skeleton_archer_sheet.png"]))
    skr = find_row_bounds(sk, min_gap=30, min_px=10)
    sk_idle = slice_row_by_count(sk, skr[0][0], skr[0][1], 4)
    sk_atk = slice_row_by_count(sk, skr[1][0], skr[1][1], 6, search_pad=18)
    sk_die = slice_row_by_count(sk, skr[2][0], skr[2][1], 6, search_pad=18)
    meta["skeleton_idle"] = pack_strip(sk_idle, os.path.join(SPRITE_DIR, "enemies", "skeleton_idle.png"), 64, 64, flip_h=True)
    meta["skeleton_attack"] = pack_strip(sk_atk, os.path.join(SPRITE_DIR, "enemies", "skeleton_attack.png"), 64, 64, flip_h=True)
    meta["skeleton_die"] = pack_strip(sk_die, os.path.join(SPRITE_DIR, "enemies", "skeleton_die.png"), 64, 64, flip_h=True)

    print("--- Boss: Demon Lord ---")
    boss = remove_magenta(Image.open(copied["boss_demon_lord_sheet.png"]))
    br = find_row_bounds(boss, min_gap=18, min_px=10)
    b_idle = slice_row_by_count(boss, br[0][0], br[0][1], 6, use_full_width=True, search_pad=22)
    b_atk = slice_row_by_count(boss, br[1][0], br[1][1], 5, use_full_width=True, search_pad=24) + slice_row_by_count(boss, br[2][0], br[2][1], 3, use_full_width=True, search_pad=30)
    b_die = slice_row_by_count(boss, br[3][0], br[3][1], 5, use_full_width=True, search_pad=24) + slice_row_by_count(boss, br[4][0], br[4][1], 5, use_full_width=True, search_pad=24)
    meta["boss_idle"] = pack_strip(b_idle, os.path.join(SPRITE_DIR, "enemies", "boss_idle.png"), 112, 112)
    meta["boss_attack"] = pack_strip(b_atk, os.path.join(SPRITE_DIR, "enemies", "boss_attack.png"), 112, 112)
    meta["boss_die"] = pack_strip(b_die, os.path.join(SPRITE_DIR, "enemies", "boss_die.png"), 112, 112)

    print("--- VFX: Fireball & Explosion ---")
    fb = remove_black(Image.open(copied["vfx_fireball_sheet.png"]), remove_white_line=True)
    fbr = find_row_bounds(fb, min_gap=20, min_px=8)
    f_fly = slice_row_by_count(fb, fbr[0][0], fbr[0][1], 4, search_pad=24)
    f_exp = slice_row_by_count(fb, fbr[1][0], fbr[1][1], 3, use_full_width=True, search_pad=24) + slice_row_by_count(fb, fbr[2][0], fbr[2][1], 3, use_full_width=True, search_pad=24)
    meta["fireball_fly"] = pack_strip(f_fly, os.path.join(SPRITE_DIR, "vfx", "fireball_fly.png"), 48, 32, align="center")
    meta["fireball_explode"] = pack_strip(f_exp, os.path.join(SPRITE_DIR, "vfx", "fireball_explode.png"), 72, 72, align="center")

    with open(os.path.join(SPRITE_DIR, "metadata.json"), "w", encoding="utf-8") as f:
        json.dump(meta, f, indent=2)
    print("\nALL EXACT STRIPS GENERATED!")


if __name__ == "__main__":
    main()
