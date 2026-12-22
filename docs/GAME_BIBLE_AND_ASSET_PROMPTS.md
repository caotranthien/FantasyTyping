# 📖 FANTASY TYPING RPG — GAME BIBLE, PROPERTY & ASSET PROMPT GUIDE

> **Mục tiêu:** Tài liệu thiết kế chuẩn để phát triển **Fantasy Typing Pixel RPG** (Godot 4.8, màn hình dọc `360×640`, góc nhìn ngang RPG + di chuyển chuyển cảnh giữa các Wave).  
> **Nguyên tắc vàng:** **100% Hoạt ảnh Pixel theo từng Frame (Sprite Sheet)** — tuyệt đối không dùng ảnh tĩnh rồi scale/xoay giả tạo.

---

## 1. QUY CHUẨN ĐỒ HỌA & HOẠT ẢNH PIXEL (TRUE PIXEL ANIMATION)

### 1.1. Kích thước lưới Pixel (Grid & Canvas)
* **Viewport gốc:** `360 × 640` (tỷ lệ 9:16).
  * Top HUD: `360 × 36`
  * Đấu trường (Arena Side-view): `360 × 394` (`y: 36..430`)
  * Bàn phím Pixel Custom: `360 × 210` (`y: 430..640`)
* **Texture Filter trong Godot:** Bắt buộc `Nearest` (đã bật sẵn trong `project.godot`).
* **Kích thước chuẩn từng nhóm Sprite (1 frame):**
  | Nhóm Asset | Kích thước / Frame | Tốc độ (FPS) | Số Frame chuẩn |
  | :--- | :---: | :---: | :---: |
  | **Hero (5 Hệ nhân vật)** | `48 × 48 px` | `8–12 FPS` | Idle `4`, Walk `6`, Cast/Attack `6`, Ult `8`, Hit `3`, Die `6` |
  | **Vũ khí (+0 → +15)** | `48 × 48 px` (cùng pivot với Hero) | `8–12 FPS` | Đồng bộ 1-1 số frame với Hero + `AuraLayer` `6` frame lặp |
  | **Quái thường** | `40 × 40 px` | `8–10 FPS` | Idle `4`, Walk `6`, Attack `6`, Hit `3`, Die `6` |
  | **Boss** | `96 × 96 px` | `8–10 FPS` | Idle `6`, Attack `8`, Special `8`, Hit `4`, Die `10` |
  | **Pet (Thú cưng)** | `24 × 24 px` | `10 FPS` | Hover/Idle `4`, Assist Attack `4` |
  | **Skill VFX (Phép thuật)** | `32×32` đến `128×128 px` | `12–16 FPS` | Projectile `4`, Impact/Explosion `6–8`, Ultimate `10–12` |
  | **Icon Trang bị / Cổ Ngữ** | `24 × 24 px` | `6 FPS` (viền động) | Rarity Shimmer `4` frame |
  | **Parallax Background** | `360 × 430 px` (lặp ngang tileable) | Cuộn khi `TRAVELING` | `3–4` lớp: Sky / Far / Mid / Ground |

### 1.2. Kiến trúc xếp lớp (Layered Animated Character)
Để **đập đồ `+0` → `+15` tự động đổi ngoại hình vũ khí & hào quang** mà không phải vẽ lại toàn bộ nhân vật:

```text
HeroNode (Node2D)
├── AuraLayer     (AnimatedSprite2D)  # Hào quang pixel sau lưng (bật từ +7 trở lên)
├── BodyLayer     (AnimatedSprite2D)  # Cơ thể + giáp/áo choàng nhân vật (không cầm vũ khí)
├── WeaponLayer   (AnimatedSprite2D)  # Sprite vũ khí theo cấp cường hóa (+0, +4, +7, +10, +13)
├── WeaponFXLayer (AnimatedSprite2D)  # Tia lửa/sét/băng/hào quang quấn quanh vũ khí
└── PetAnchor     (Node2D)            # Điểm gắn Thú cưng bay theo
```
* **Quy tắc đồng bộ:** Khi `BodyLayer.play("attack")` chạy ở frame `i`, `WeaponLayer` luôn cùng `animation` và cùng `frame = i` (thông qua signal `frame_changed` hoặc gọi hàm `sync_layers()`).

---

## 2. HỆ THỐNG PROPERTY & CẤU TRÚC DỮ LIỆU (JSON-READY)

### 2.1. 5 Hệ Nhân vật (Classes)

| Class ID | Tên Hệ | Cơ chế gõ đặc trưng | Chỉ số gốc (HP / ATK / ULT) | Hoạt ảnh riêng cần vẽ |
| :--- | :--- | :--- | :---: | :--- |
| `mage` | **Pháp Sư** | Gõ xong từ tích tụ Lửa/Băng/Sét đánh lan | `5 HP / 1 DMG / +15% ULT` | Giơ gậy tụ cầu phép, áo choàng bay mạnh |
| `assassin` | **Sát Thủ** | Gõ xong từ `< 1.0s` nổ **Crit x2**; 2 chữ đầu kết liễu quái yếu | `4 HP / 1–2 DMG / +18% ULT` | Chém lướt bóng tối (Dash Slash) & tàn ảnh |
| `knight` | **Kiếm Sĩ** | Có **Khiên Chắn** miễn nhiễm 1 lần gõ sai không mất Combo; đẩy lùi quái | `7 HP / 1 DMG / +12% ULT` | Vung kiếm tạo sóng khí + giơ khiên phát sáng |
| `ranger` | **Xạ Thủ** | **Mỗi 1 chữ cái đúng bắn 1 mũi tên** ngay lập tức (dễ chơi) | `5 HP / 0.35 DMG mỗi chữ / +14% ULT` | Kéo cung bật dây liên thanh, ống tên rung |
| `necromancer` | **Triệu Hồi Sư** | Diệt quái từ dài (≥ 7 chữ) gọi **Linh hồn xương** tự đánh hộ | `5 HP / 1 DMG / +15% ULT` | Đọc sách cổ ngữ, tay tỏa khói xanh ma mị |

**Mẫu JSON (`data/classes.json`):**
```json
{
  "id": "mage",
  "name": "Pháp Sư",
  "base_hp": 5,
  "base_dmg": 1,
  "ult_rate": 1.0,
  "typing_mode": "word_complete",
  "passive_id": "elemental_overload",
  "sprite_dir": "res://assets/sprites/heroes/mage/"
}
```

### 2.2. Vũ khí & Cơ chế Đập Đồ Đổi Ngoại Hình (`+0` → `+15`)

#### Bảng tỷ lệ cường hóa & rủi ro (Xử lý trên Server ở Giai đoạn 2)
| Cấp độ | Tỷ lệ thành công | Hình phạt khi thất bại | Chi phí Vàng / Đá |
| :---: | :---: | :--- | :--- |
| `+0 → +3` | `100%` | An toàn (không tụt) | `50 – 150G` + 1 Đá Thường |
| `+4 → +5` | `80% – 70%` | An toàn (giữ nguyên cấp) | `250 – 400G` + 2 Đá Thường |
| `+6 → +7` | `55% – 45%` | **Tụt 1 cấp** | `700 – 1,000G` + 1 Đá Hiếm |
| `+8 → +10` | `35% – 25%` | **Tụt 1 cấp** (cần Bùa Bảo Hộ để giữ cấp) | `1,500 – 3,000G` + 2 Đá Hiếm |
| `+11 → +12` | `18% – 14%` | **Nguy cơ vỡ đồ** (rớt về `+7` hoặc mất nếu không dùng Bùa) | `4,500 – 7,000G` + 1 Đá Cổ Ngữ |
| `+13 → +15` | `10% – 5%` | **Vỡ hoàn toàn** nếu không có **Bùa Thần Thánh** | `10,000 – 25,000G` + 3 Đá Cổ Ngữ |

#### 5 Bậc Tiến Hóa Ngoại Hình Vũ Khí (Visual Evolution)
| Bậc | Cấp cường hóa | Thay đổi hình dáng Sprite | Hoạt ảnh Hào Quang (`WeaponFXLayer`) | Đổi hiệu ứng Đạn phép / Chém |
| :---: | :---: | :--- | :--- | :--- |
| **Tier 1** | `+0 → +3` | Gỗ/sắt thô sơ, đơn giản, không phát sáng | Không có | Đạn nhỏ đơn sắc (`#ffcf40`), tia lửa 4 frame |
| **Tier 2** | `+4 → +6` | Đính **viên ngọc nhỏ** / khắc đường rune bạc | Lấp lánh nhẹ 4 frame (xanh dương/lục nhạt) | Đạn lớn hơn + đuôi sao băng ngắn |
| **Tier 3** | `+7 → +9` | Mọc **gai kim loại / cánh pha lê**, đổi tông màu rực | Lửa/sét pixel mảnh chạy dọc vũ khí (`6 frame`) | Đạn kéo tia plasma + rung màn hình nhẹ |
| **Tier 4** | `+10 → +12` | **Kích thước phóng đại 1.2x**, đá quý lõi xoay lơ lửng | Hào quang **2 lớp** + vòng rune xoay dưới chân Hero | Nổ sóng xung kích pixel + để lại tàn lửa |
| **Tier 5** | `+13 → +15` | **Hình dạng Thần Thoại** (cánh thiên thần/sừng rồng/mắt quỷ) | **Bão năng lượng vàng/đỏ/tím** + hạt bay liên tục (`8 frame`) | **Skill đổi màu & thêm tia phụ** (hit-stop `40ms` cực đã!) |

**Mẫu JSON (`data/weapons.json`):**
```json
{
  "id": "staff_ember",
  "class": "mage",
  "name": "Trượng Hỏa Diệm",
  "rarity": "epic",
  "enhance_level": 12,
  "visual_tier": 4,
  "atk_bonus": 14,
  "substats": [
    { "type": "short_word_dmg_pct", "value": 15 },
    { "type": "auto_finish_chance", "value": 10 }
  ],
  "visual_tiers": {
    "1": { "sheet": "staff_ember_t1.png", "fx": "", "proj_color": "#ffcf40" },
    "2": { "sheet": "staff_ember_t2.png", "fx": "fx_glint_blue.png", "proj_color": "#ffae33" },
    "3": { "sheet": "staff_ember_t3.png", "fx": "fx_flame_wrap.png", "proj_color": "#ff7824" },
    "4": { "sheet": "staff_ember_t4.png", "fx": "fx_rune_orbit.png", "proj_color": "#ff451a" },
    "5": { "sheet": "staff_ember_t5.png", "fx": "fx_mythic_aura.png", "proj_color": "#ffe14d" }
  }
}
```

### 2.3. Hệ thống Skill & Hiệu ứng Pixel VFX (Frame-by-Frame)
| Skill ID | Tên Skill | Kích thước VFX | Chuỗi Frame Pixel bắt buộc |
| :--- | :--- | :---: | :--- |
| `fireball` | **Cầu Lửa** | `32×32` bay / `64×64` nổ | Bay: `4 frame` lửa cuộn. Nổ: `6 frame` chớp trắng → cam → đỏ → khói đen tan biến |
| `chain_lightning` | **Sét Nhảy Chuỗi** | `16×64` nối (tileable) | `5 frame` tia sét ziczac đổi hình mỗi frame + `4 frame` tia lửa xanh ở điểm giật |
| `frost_nova` | **Vòng Băng** | `96×96` | `7 frame` tinh thể băng mọc từ mặt đất → tỏa sóng tuyết → đóng băng quái (`ice_overlay` `4 frame`) |
| `meteor_storm` | **Mưa Thiên Thạch (ULT)** | `64×96` rơi / `96×64` nổ | `4 frame` thiên thạch rực rơi chéo → `8 frame` cột lửa + nứt đất pixel + mảnh đá văng |
| `shadow_slash` | **Trảm Ảnh** | `64×64` | `5 frame` vệt chém hình lưỡi liềm tím-đen → tia chớp trắng cắt ngang |
| `echo_rune` | **Cổ Ngữ Vọng** | `40×40` | `6 frame` vòng tròn ký tự vàng xoay thu nhỏ vào chữ cái cuối rồi nổ sáng |
| `forge_burst` | **Hiệu ứng Đập Đồ** | `96×96` | Thành công: `8 frame` búa đập tia vàng + chữ `SUCCESS!` bùng sáng. Thất bại: `6 frame` khói xám + nứt vỡ |

### 2.4. Quái vật, Boss, Pet & Phím Cổ Ngữ (Rune Keycaps)
* **Quái thường:**
  * `slime` (nhanh, máu thấp): `idle(4)`, `walk(6)`, `attack(6)`, `hit(3)`, `die(6)` (vỡ thành giọt nước xanh).
  * `goblin` (nhanh, thanh tấn công ngắn): `idle(4)`, `walk(6)`, `attack(6)` (chém dao găm), `hit(3)`, `die(6)`.
  * `skeleton_archer` (tầm xa): `idle(4)`, `walk(6)`, `attack(6)` (giương cung bắn tên), `hit(3)`, `die(6)` (sụp thành đống xương).
  * `dark_healer` (hàng sau, hồi máu cho đồng minh): `idle(4)`, `cast_heal(6)`, `hit(3)`, `die(6)`.
* **Boss (mỗi 3 Wave):**
  * `demon_lord` (Wave 3, 18...): `idle(6)`, `slash(8)`, `fire_wave(8)`, `hit(4)`, `die(10)` (nổ tung thành tro lửa).
  * `frost_dragon` (Wave 6, 21...): bay lơ lửng vỗ cánh `idle(6)`, `breath_ice(8)`, `hit(4)`, `die(10)`.
  * `lich_king` (Wave 9, 24...): triệu hồi + nguyền rủa che chữ `idle(6)`, `summon(8)`, `hit(4)`, `die(10)`.
* **Pet (Thú cưng bay cạnh Hero):**
  * `ember_spirit` (Lửa): mỗi 5s tự bắn 1 tàn lửa. (`idle(4)`, `shoot(4)`)
  * `frost_owl` (Băng): giảm 15% tốc độ thanh tấn công quái. (`flap(4)`, `screech(4)`)
* **Phím Cổ Ngữ (Rune Keycaps — cơ chế độc quyền):**
  * Gắn ngọc lên các phím `A–Z` trên bàn phím Pixel (`fire_rune`, `heal_rune`, `gold_rune`, `ice_rune`).
  * Phím có gắn ngọc sẽ có **khung pixel phát sáng động (`4 frame`)** — gõ trúng phím đó kích hoạt hiệu ứng ngay lập tức!

---

## 3. THIẾT KẾ ÂM THANH FANTASY (HOÀNH TRÁNG & DỄ BẮT TAI)

### 3.1. Nhóm SFX (Hiệu ứng âm thanh) & Mẹo tạo cảm giác "Đã Tai"
| Sự kiện | Phong cách âm thanh | Mẹo kỹ thuật trong Godot (`AudioStreamPlayer`) |
| :--- | :--- | :--- |
| **Gõ đúng 1 chữ cái** | Tiếng **bấm phím cơ gỗ / tinh thể pha lê** ngắn (`40–60ms`), ấm tai | **Tăng `pitch_scale` dần theo Combo** (`1.0 → 1.65`) theo thang âm ngũ cung — gõ nhanh nghe như đánh đàn! |
| **Gõ sai chữ** | Tiếng **"cạch" đục / khiên rung trầm** (không chói tai) | Kèm `pitch_scale` ngẫu nhiên `0.9–1.0` |
| **Hoàn thành từ (Bắn phép)** | Tiếng **tung phép "whoosh + chime"** hòa hợp với hệ nhân vật | Layer 2 âm thanh: tiếng cast phép + tiếng nổ khi trúng mục tiêu |
| **Chí mạng / Combo x10, x20** | Tiếng **chuông vàng ngân + sấm ngắn** tạo hưng phấn | Phát trên kênh SFX ưu tiên cao để không bị nuốt tiếng |
| **ULT — Meteor Storm** | **Kèn đồng (Brass Hit) → Tiếng thiên thạch rít → Vụ nổ trầm (Sub-bass)** | Bật ducking giảm BGM `-6dB` trong `0.8s` để cú nổ nghe cực hoành tráng |
| **Quái xuất hiện / Chuyển cảnh** | Tiếng **bước chân trên đá / tiếng gió rít** nhẹ khi cuộn màn hình | Lặp nhẹ trong `1.3s` khi `State.TRAVELING` |
| **Cảnh báo Boss** | **Tiếng tù và chiến trận (War Horn) 16-bit** trầm vang + trống dồn | Đổi ngay sang nhạc nền Boss |
| **Thợ rèn Đập đồ (`+0 → +15`)** | 3 tiếng **"KENG! KENG! KENG!"** đập đe rền vang → khoảng lặng `0.4s` hồi hộp | **Thành công:** hợp âm *Fanfare* lấp lánh (+13 trở lên thêm tiếng đồng ca). **Thất bại:** tiếng sắt nứt. **Vỡ đồ:** tiếng pha lê vỡ tan! |

### 3.2. Nhạc nền (BGM — 16-bit Orchestral Fantasy)
* **Màn hình chính / Lò Rèn / Túi đồ:** Đàn Harp + Sáo + Chuông nhẹ (ấm cúng, thư giãn, vòng lặp `90s`).
* **Moonlit Forest / Ancient Ruins:** Sáo + Pizzicato String + Nhịp trống phiêu lưu (`115 BPM`).
* **Castle Gate / Volcanic Cavern:** Dàn dây nhanh + Trống chiến + Brass trầm (`132 BPM`).
* **Frozen Peaks:** Chuông băng (Celesta) + Pad huyền bí (`110 BPM`).
* **Trận Boss:** Orchestral Chiptune kịch tính, hợp xướng nhẹ, nhịp dồn dập (`148 BPM`).

### 3.3. Công cụ miễn phí để tự làm toàn bộ âm thanh
* **Tạo SFX 16-bit:** [ChipTone](https://sfbgames.itch.io/chiptone) hoặc [jsfxr](https://sfxr.me/) (tải về miễn phí, xuất `.wav`).
* **SFX Fantasy chất lượng cao miễn phí:** [Pixabay Sound Effects](https://pixabay.com/sound-effects/) / [Freesound.org](https://freesound.org/) (tìm: *magic spell, anvil hammer, glass shatter, war horn, wooden click*).
* **Tạo BGM Orchestral 16-bit:** [itch.io Free Fantasy Music](https://itch.io/game-assets/free/tag-music/tag-fantasy) hoặc dùng AI tạo nhạc (Suno/Udio gói miễn phí để làm bản thử nghiệm).

---

## 4. BỘ PROMPT ĐẦY ĐỦ TẠO ASSET BẰNG NANO BANANA

> **Lưu ý khi dùng prompt Sprite Sheet:**
> * Luôn giữ nền **một màu chroma duy nhất** (`solid flat pure magenta #FF00FF background`) để xóa nền cực sạch và cắt frame dễ dàng trong Godot.
> * Sau khi tạo ảnh, có thể dùng tool miễn phí (như **LibreSprite**, **Aseprite**, hoặc script Python `Pillow`) để xóa nền `#FF00FF` và căn đều từng frame trước khi đưa vào `res://assets/`.

### 4.1. Hero Sprite Sheets (5 Hệ Nhân Vật — Không cầm vũ khí để gắn `WeaponLayer`)

**1) Pháp Sư (Mage — Base Body)**
```text
16-bit pixel art horizontal sprite sheet of a side-view hooded fantasy mage character facing right, empty hands raised slightly as if holding a staff (NO weapon drawn in hand, weapon will be overlaid separately). Dark purple and indigo robe with gold trim, glowing yellow eyes inside deep hood shadow. 48x48 pixel grid per frame, crisp dark pixel outline, vibrant retro SNES style, NO anti-aliasing, NO blur, evenly spaced frames in a single horizontal row on a solid flat pure magenta #FF00FF background.
Include 2 separate rows:
Row 1 (Idle, 4 frames): subtle breathing bob and flowing robe hem.
Row 2 (Cast Attack, 6 frames): leaning forward, hood rippling, casting gesture thrusting right arm forward, recovering.
```

**2) Sát Thủ (Assassin — Base Body)**
```text
16-bit pixel art horizontal sprite sheet of a side-view agile fantasy assassin ninja facing right, dark teal cloak, crimson scarf blowing back, glowing cyan eyes, empty hands in combat stance (NO weapon drawn). 48x48 pixel grid per frame, crisp dark pixel outline, retro SNES style, NO blur, evenly spaced frames on a solid flat pure magenta #FF00FF background.
Row 1 (Idle, 4 frames): crouched breathing bounce, scarf waving.
Row 2 (Dash Slash, 6 frames): quick forward lunge pose, spinning strike motion, scarf whipping, recovery.
```

**3) Kiếm Sĩ (Knight — Base Body)**
```text
16-bit pixel art horizontal sprite sheet of a side-view heroic fantasy knight facing right, silver steel armor with royal blue cape and gold shoulder trim, empty right hand raised for a sword (NO weapon drawn). 48x48 pixel grid per frame, crisp dark pixel outline, retro SNES style, NO blur, evenly spaced frames on a solid flat pure magenta #FF00FF background.
Row 1 (Idle, 4 frames): sturdy breathing stance, cape gently swaying.
Row 2 (Slash Attack, 6 frames): pulling arm back, powerful forward swing pose, brief follow-through, returning to stance.
```

**4) Xạ Thủ (Ranger — Base Body)**
```text
16-bit pixel art horizontal sprite sheet of a side-view forest elf ranger facing right, emerald green cloak, leather armor, quiver on back, empty hands positioned as if drawing a bow (NO bow drawn). 48x48 pixel grid per frame, crisp dark pixel outline, retro SNES style, NO blur, evenly spaced frames on a solid flat pure magenta #FF00FF background.
Row 1 (Idle, 4 frames): light agile bounce, cloak fluttering.
Row 2 (Shoot, 6 frames): pulling back imaginary bowstring, releasing with slight recoil, resetting aim.
```

**5) Triệu Hồi Sư (Necromancer — Base Body)**
```text
16-bit pixel art horizontal sprite sheet of a side-view dark fantasy necromancer facing right, tattered charcoal and emerald-green hooded robe, bone shoulder pauldrons, glowing pale green eyes, empty raised hands (NO weapon drawn). 48x48 pixel grid per frame, crisp dark pixel outline, retro SNES style, NO blur, evenly spaced frames on a solid flat pure magenta #FF00FF background.
Row 1 (Idle, 4 frames): floating dark cloak sway, subtle breathing.
Row 2 (Summon Cast, 6 frames): lifting both hands upward dramatically summoning energy, cloak billowing, lowering back down.
```

---

### 4.2. Bộ Tiến Hóa Ngoại Hình Vũ Khí (Đập Đồ `+0` → `+15`)

**6) Trượng Pháp Sư (Staff Evolution — 5 Tiers in 1 Sheet)**
```text
16-bit pixel art showcase grid showing 5 evolution tiers of the exact same fantasy wizard staff arranged left to right on a solid flat pure magenta #FF00FF background. Crisp pixel outlines, vibrant glowing colors, NO blur, NO text labels:
1. Tier 1 (+0 Basic): simple carved wooden staff with tiny dull glass bead.
2. Tier 2 (+4 Rare): polished dark wood staff with glowing blue sapphire crystal and silver ring.
3. Tier 3 (+7 Epic): ornate golden-trimmed staff topped with floating amber flame crystal and metallic spikes.
4. Tier 4 (+10 Legendary): grand winged crystal staff with orbiting rune shards and blazing orange fire core.
5. Tier 5 (+15 Mythic): colossal angelic-dragon relic staff with golden wings, radiant crimson-gold sunburst orb, crackling divine energy sparks.
```

**7) Kiếm / Dao Găm Tiến Hóa (Sword Evolution — 5 Tiers)**
```text
16-bit pixel art showcase grid showing 5 evolution tiers of the exact same fantasy broadsword arranged left to right vertically upright on a solid flat pure magenta #FF00FF background. Crisp pixel art, NO blur, NO text labels:
1. Tier 1 (+0): plain chipped iron sword with leather grip.
2. Tier 2 (+4): gleaming steel sword with blue glowing rune etched along blade.
3. Tier 3 (+7): ornate dragon-hilt blade wreathed in sharp pixel flames.
4. Tier 4 (+10): widened runic greatsword with glowing golden core and floating crystal shards.
5. Tier 5 (+15 Mythic): massive legendary god-slayer sword with radiant winged crossguard, molten gold-purple energy blade, electric pixel lightning aura.
```

**8) Hào Quang Động Quấn Vũ Khí (`WeaponFXLayer` & `AuraLayer` Sprite Sheet)**
```text
16-bit pixel art horizontal animation sprite sheet (6 evenly spaced frames) of a blazing golden-crimson mythic aura ring and crackling energy flames designed to loop behind a fantasy RPG hero. 64x64 pixel grid per frame, vibrant additive-style glowing yellow, orange, and magenta pixels, NO character inside, NO blur, on a solid flat pure black #000000 background.
```

---

### 4.3. Quái Vật & Boss Sprite Sheets (Quay Mặt Sang Trái)

**9) Slime Xanh (Enemy)**
```text
16-bit pixel art horizontal sprite sheet of a cute-fierce emerald green fantasy slime monster facing left, glossy highlight, expressive dark eyes. 40x40 pixel grid per frame, crisp dark pixel outline, solid flat pure magenta #FF00FF background.
Row 1 (Idle, 4 frames): bouncy squash-and-stretch jiggle.
Row 2 (Attack, 6 frames): compressing back, lunging left fast as a blob spike, bouncing back.
Row 3 (Die, 6 frames): bursting upward into smaller green liquid droplets that fade out.
```

**10) Goblin Chiến Binh (Enemy)**
```text
16-bit pixel art horizontal sprite sheet of a side-view sneaky fantasy goblin warrior facing left, green skin, pointed ears, brown leather vest, holding a short rusty dagger forward. 40x40 pixel grid per frame, crisp pixel outline, solid flat pure magenta #FF00FF background.
Row 1 (Idle, 4 frames): hunched breathing stance, twitching ear.
Row 2 (Attack, 6 frames): raising dagger, leaping slash forward left, landing back.
Row 3 (Die, 6 frames): recoil, tumbling backward, disappearing in small white pixel puff.
```

**11) Skeleton Cung Thủ (Enemy)**
```text
16-bit pixel art horizontal sprite sheet of a side-view undead skeleton archer facing left, ivory skull with glowing red eye sockets, wooden recurve bow and arrow. 40x40 pixel grid per frame, crisp pixel outline, solid flat pure magenta #FF00FF background.
Row 1 (Idle, 4 frames): slight rattling posture holding bow.
Row 2 (Attack, 6 frames): pulling bowstring tight, firing arrow left with snap, lowering bow.
Row 3 (Die, 6 frames): bones shattering and collapsing cleanly to the ground.
```

**12) Boss Quỷ Vương — Demon Lord (Boss)**
```text
16-bit pixel art horizontal sprite sheet of an imposing horned Demon Lord boss monster facing left, towering dark crimson armored body, flowing tattered black cape, golden spiked crown, glowing orange eyes, wielding a massive dark flaming greatsword. 96x96 pixel grid per frame, crisp detailed SNES boss pixel art, solid flat pure magenta #FF00FF background.
Row 1 (Idle, 6 frames): heavy menacing breathing, cape billowing, sword flames flickering.
Row 2 (Slash Attack, 8 frames): raising greatsword overhead engulfed in fire, violent downward cleave toward left, shockwave embers, recovery.
Row 3 (Die, 10 frames): staggering backward, armor cracking with bright yellow light, bursting into dark fire and ash.
```

---

### 4.4. Skill VFX Sprite Sheets (100% Hoạt Ảnh Pixel)

**13) Cầu Lửa & Vụ Nổ (Fireball Projectile + Impact)**
```text
16-bit pixel art VFX sprite sheet on a solid flat pure black #000000 background, crisp pixel edges, NO blur:
Row 1 (4 frames, 32x32 each): blazing orange-gold fireball flying horizontally right with roaring trailing pixel flame tongues.
Row 2 (6 frames, 64x64 each): dramatic pixel explosion expanding from bright white flash, yellow star burst, orange fire ring, billowing crimson-gray smoke puffs dispersing outward.
```

**14) Sét Nhảy Chuỗi (Chain Lightning)**
```text
16-bit pixel art VFX horizontal sprite sheet (5 evenly spaced frames) of a horizontal jagged electric lightning bolt beam spanning left to right, bright white core with glowing electric cyan and blue pixel sparks arcing off it. Each frame reshapes the lightning zig-zag dramatically for fast flickering animation. Solid flat pure black #000000 background, NO blur.
```

**15) Vòng Băng Đóng Băng (Frost Nova)**
```text
16-bit pixel art VFX horizontal sprite sheet (7 evenly spaced frames, 96x96 per frame) of a fantasy ice frost nova eruption: tiny blue frost ring appearing, sharp ice crystal spikes bursting upward from the ground, shimmering snow mist expanding, crystals shattering into sparkling cyan ice shards. Solid flat pure black #000000 background, NO blur.
```

**16) Mưa Thiên Thạch (ULT — Meteor Storm)**
```text
16-bit pixel art VFX horizontal sprite sheet (8 evenly spaced frames, 96x96 per frame) of a massive blazing meteor crashing diagonally downward into the ground: streaking molten fireball rock, blinding golden-white impact flash, towering vertical fire pillar eruption, cracked glowing crater embers fading out. Solid flat pure black #000000 background, NO blur.
```

**17) Đập Đồ Thành Công / Thất Bại (Blacksmith Forge VFX)**
```text
16-bit pixel art VFX sprite sheet on a solid flat pure black #000000 background, NO blur:
Row 1 (6 frames, 64x64 each): glowing golden forging hammer strike burst radiating crisp star sparks and holy light rays (for enhancement SUCCESS).
Row 2 (6 frames, 64x64 each): dark cracked shatter flash with gray metal shards and puffing smoke (for enhancement FAIL/BREAK).
```

---

### 4.5. Pet (Thú Cưng) Sprite Sheets

**18) Pet Đốm Lửa (Ember Spirit)**
```text
16-bit pixel art horizontal sprite sheet of a cute floating baby fire spirit pet facing right, bright orange-gold flame body with tiny cute eyes and wispy tail. 24x24 pixel grid per frame, crisp pixel outline, solid flat pure magenta #FF00FF background.
Row 1 (Idle Hover, 4 frames): bobbing happily with flickering flame tip.
Row 2 (Spit Ember, 4 frames): puffing cheeks and launching a tiny spark right.
```

**19) Pet Cú Băng (Frost Owl)**
```text
16-bit pixel art horizontal sprite sheet of a cute miniature icy-blue fantasy owl pet facing right with glowing white feather tips. 24x24 pixel grid per frame, crisp pixel outline, solid flat pure magenta #FF00FF background.
Row 1 (Hover Flap, 4 frames): flapping wings smoothly in place.
Row 2 (Frost Pulse, 4 frames): spreading wings wide emitting tiny cyan frost sparkles.
```

---

### 4.6. 5 Bối Cảnh Side-View Cuộn Ngang (Parallax Biomes)

> Dùng **tỷ lệ 9:16** (hoặc ngang **16:9** rồi cắt phần trên `y: 0..430` để cuộn parallax mượt hơn).

**20) Moonlit Forest (Rừng Đêm Ánh Trăng)**
```text
16-bit pixel art seamless horizontally tileable side-view fantasy RPG background scene (no characters, no UI, no text). Deep midnight blue starry sky with a bright glowing full moon, distant misty castle silhouette on hills, dark layered pine trees, warm glowing amber lantern posts along a cobblestone forest road across the bottom third. Crisp vibrant SNES pixel art, flat ground line ready for characters.
```

**21) Ancient Ruins (Phế Tích Cổ Đại)**
```text
16-bit pixel art seamless horizontally tileable side-view fantasy RPG background scene (no characters, no UI, no text). Deep violet twilight sky with floating glowing dust motes, crumbling ancient marble arches and moss-covered pillars, mysterious glowing cyan rune lanterns, cracked purple-gray stone temple road across the bottom third. Crisp vibrant pixel art.
```

**22) Castle Gate (Cổng Thành Hoàng Hôn)**
```text
16-bit pixel art seamless horizontally tileable side-view fantasy RPG background scene (no characters, no UI, no text). Dramatic crimson-amber dusk sky, imposing gothic stone castle battlements and tall towers, crimson heraldic banners swaying, flickering wall braziers, dark stone courtyard bridge path across the bottom third. Crisp vibrant pixel art.
```

**23) Volcanic Cavern (Hang Núi Lửa)**
```text
16-bit pixel art seamless horizontally tileable side-view fantasy RPG background scene (no characters, no UI, no text). Dark smoky ember cavern ceiling, glowing jagged volcanic rock silhouettes, bright orange molten lava waterfalls in the distance, obsidian basalt path with subtle glowing orange lava cracks across the bottom third. Crisp vibrant pixel art.
```

**24) Frozen Peaks (Đỉnh Núi Tuyết)**
```text
16-bit pixel art seamless horizontally tileable side-view fantasy RPG background scene (no characters, no UI, no text). Icy teal-blue aurora night sky with softly falling pixel snow, towering jagged snow-capped mountain peaks, frost-covered pine trees, sparkling icy-blue lantern posts, frozen cobblestone path topped with snow drifts across the bottom third. Crisp vibrant pixel art.
```

---

### 4.7. Giao Diện, Lò Rèn & Phím Cổ Ngữ (UI / Props)

**25) Lò Rèn & Đe Thợ Rèn Động (Blacksmith Forge Anvil)**
```text
16-bit pixel art horizontal sprite sheet (4 evenly spaced frames) of a cozy fantasy stone blacksmith anvil sitting beside a glowing orange forge furnace with embers rising and fire flickering. 64x64 pixel grid per frame, crisp pixel outline, warm lighting, solid flat pure magenta #FF00FF background.
```

**26) Bộ Icon Phẩm Chất, Đá Cường Hóa, Bùa & Cổ Ngữ**
```text
16-bit pixel art RPG item icon pack neatly spaced in a 4x3 grid on a solid flat pure magenta #FF00FF background, NO text labels, crisp dark outlines, 24x24 pixel style each:
Row 1: iron enhancement stone, glowing blue rare stone, radiant purple rune stone, golden mythic crystal.
Row 2: yellow protection scroll, crimson sacred scroll, gold coin stack, ruby health potion.
Row 3: fiery rune gem keycap, icy rune gem keycap, lightning rune gem keycap, emerald healing rune keycap.
```

**27) Khung Bàn Phím Pixel & Nút Bấm (`PixelKeyboard` Skin)**
```text
16-bit pixel art mobile UI kit on a solid flat pure magenta #FF00FF background, crisp fantasy wood-and-carved-stone style with riveted brass corners, NO text:
- 1 wide dark rectangular frame for a mobile game keyboard
- 3 square stone keycap buttons in 3 states: normal dark slate, hovered warm bronze, pressed glowing bright gold
- 1 ornate golden rectangular ultimate button frame
- 5 heart icons (full red glossy heart, empty cracked dark heart)
```

---

## 5. CÁCH ĐƯA ASSET VÀO GODOT 4 (CẤU TRÚC THƯ MỤC)

```text
res://assets/
├── audio/
│   ├── bgm/            # forest.ogg, ruins.ogg, boss.ogg, forge.ogg
│   └── sfx/            # type_click.wav, spell_fire.wav, anvil_hit.wav, enhance_ok.wav, shatter.wav
├── fonts/              # Font pixel hỗ trợ tiếng Việt (ví dụ: Silkscreen / VT323 / PressStart2P)
├── sprites/
│   ├── heroes/         # mage/, assassin/, knight/, ranger/, necromancer/
│   ├── weapons/        # staff_ember_t1..t5.png, sword_t1..t5.png
│   ├── enemies/        # slime.png, goblin.png, skeleton_archer.png, demon_lord.png
│   ├── pets/           # ember_spirit.png, frost_owl.png
│   ├── vfx/            # fireball.png, chain_lightning.png, frost_nova.png, meteor.png, mythic_aura.png
│   ├── backgrounds/    # biome_0_forest.png .. biome_4_frozen.png (tách far/mid/ground)
│   └── ui/             # icons.png, keyboard_frame.png, rune_keycaps.png, anvil.png
```

### Checklist tích hợp nhanh `AnimatedSprite2D` trong Godot 4:
1. Nhập ảnh PNG sprite sheet → Kiểm tra Import tab: `Filter = Nearest` (mặc định của project đã đúng).
2. Thêm node `AnimatedSprite2D` → tạo `SpriteFrames` → bấm biểu tượng **Add frames from Sprite Sheet** (lưới cột × hàng) → chọn đúng số frame mỗi animation (`idle`, `walk`, `attack`, `hit`, `die`) → đặt FPS `8–12`.
3. Với `WeaponLayer` và `BodyLayer`, kết nối signal `body_sprite.frame_changed` để tự gán `weapon_sprite.animation = body_sprite.animation` và `weapon_sprite.frame = body_sprite.frame`.
4. Với **VFX nền đen (`#000000`)** như Cầu lửa, Sét, Mưa Thiên Thạch: tạo `CanvasItemMaterial` đặt **`Blend Mode = Add`** — nền đen tự động trong suốt 100% và hiệu ứng phép phát sáng cực đẹp!
