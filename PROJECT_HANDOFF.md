# Fantasy Typing Pixel RPG — PROJECT_HANDOFF.md

Tài liệu bàn giao để tiếp tục phát triển dự án trên máy tính khác (không phụ thuộc công cụ AI cũ).

---

## 1. Tổng quan & Cấu hình Godot
- **Engine:** Godot 4.8 (`GL Compatibility`)
- **Màn hình:** Dọc `360×640`, stretch aspect `keep_width`
- **Texture Filter:** `Nearest` (giữ nét pixel sắc, tuyệt đối không làm mờ/glow nhân tạo)
- **Main Scene:** `res://scenes/start_screen.tscn`
- **Autoload:** `PlayerProfile` → `res://scripts/player_profile.gd`
- **Custom Theme:** `res://assets/theme/pixel_theme.tres`
- **GitHub Repo:** `https://github.com/caotranthien/FantasyTyping.git` (nhánh `main`)

---

## 2. Bản đồ thư mục & file chính

### Scenes (`scenes/`)
| File | Chức năng |
| :--- | :--- |
| `start_screen.tscn` | Màn hình bắt đầu, Đăng nhập / Đăng ký riêng, Google/Facebook OAuth, Chơi Khách, Bảng xếp hạng Online, Tạo nhân vật chọn 5 hệ |
| `lobby.tscn` | Sảnh chính 5 tab (`Tướng`, `Túi`, `Sảnh`, `Rèn`, `Shop`), icon rail trái/phải, chọn Chương 1–5, Cài đặt (đổi ngôn ngữ `VI/EN`, Đăng xuất), BXH |
| `main.tscn` | Màn hình chiến đấu góc nhìn ngang, 3 vị trí quái so le + Boss, chuyển cảnh di chuyển giữa các đợt (`TRAVELING`), chọn skill roguelike, Game Over |
| `enemy.tscn` | Prefab quái/Boss có hoạt ảnh `idle`/`attack`/`die`, banner chữ, thanh máu/đồng hồ tấn công |
| `pixel_keyboard.tscn` | Bàn phím QWERTY pixel tùy biến (`y: 430..640`) tích hợp thanh tiến độ nút ULT |

### Scripts (`scripts/`)
| File | Chức năng |
| :--- | :--- |
| `player_profile.gd` | Lưu local (`user://player_profile.json`), kết nối Supabase REST, Google/Facebook OAuth qua local `TCPServer` cổng `8765`, đồng bộ Cloud, BXH, từ điển đa ngôn ngữ `I18N` (`vi`/`en`), tính lực chiến CP |
| `sprite_helper.gd` | Tiện ích cắt sprite strip ngang bằng `AtlasTexture` (`add_strip_anim`) |
| `start_screen.gd` | Logic đăng nhập/đăng ký, OAuth, bảng xếp hạng, chọn hệ tạo nhân vật |
| `lobby.gd` | Logic Sảnh 5 tab, Lò rèn đập đồ `+0 → +15`, Gacha rương Shop, đổi Vàng↔Kim Cương, nhận thưởng Nhiệm vụ / Điểm danh / AFK, Cài đặt & đổi ngôn ngữ |
| `main.gd` | Vòng lặp chiến đấu gõ chữ, spawn wave, skill roguelike, đồng bộ kỷ lục lên Supabase khi Game Over |
| `arena_view.gd` | Cuộn vô tận 5 nền biome, hiển thị Pet (`ember_idle.png`), nhân vật 5 hệ và lớp vũ khí cầm tay (`staff`/`sword` bậc `T1..T5`) |
| `enemy.gd` | AI hoạt ảnh & hướng quay mặt quái (`slime`, `goblin`, `skeleton`, `boss`) |
| `spell_projectile.gd` | Đường đạn cầu lửa + vụ nổ pixel (`BLEND_MODE_ADD`) |
| `pixel_keyboard.gd` | Điều khiển bàn phím ảo pixel, preview chuỗi đang gõ & nút ULT |

### Data & Fonts
- `data/words.json`: Kho từ vựng 3 độ khó (`easy`: 32, `medium`: 28, `hard`: 22)
- `assets/fonts/BeVietnamPro-Bold.ttf`: Font chính (hỗ trợ tiếng Việt, cấu hình trong `assets/theme/pixel_theme.tres`)
- `assets/fonts/Lora-Bold.ttf`: Font serif cho nút `CHIẾN ĐẤU / BATTLE`
- `assets/fonts/PixelifySans-Bold.ttf`: Font pixel dự phòng

### Tools (`tools/`) — cần Python 3 + `pillow` + `numpy`
- `tools/process_assets.py`: Cắt nhân vật, trượng, quái/Boss, Pet, VFX cầu lửa, nền biome từ `assets/raw/`
- `tools/process_ui_assets.py`: Xử lý UI màn Đăng nhập / Tạo nhân vật (`assets/sprites/ui/`)
- `tools/process_lobby_ui.py`: Xử lý icon rail, rương gacha, UI Sảnh
- `tools/process_exact_lobby.py`: Cắt các mảnh UI Sảnh khớp mẫu (`exact_*.png`)

### Docs (`docs/`)
- `docs/GAME_BIBLE_AND_ASSET_PROMPTS.md`: Thiết kế tổng thể
- `docs/hero_weapon_tiers_prompts_batch.txt`: **25 prompt Đợt 1** (5 hệ × 5 bậc vũ khí `hero_<class>_t1..t5`, định dạng `tên_file:prompt`)
- `docs/asset_prompts_batch.txt`: 27 prompt đợt gốc (đã xử lý phần chính)
- `docs/ui_prompts_batch.txt`, `docs/lobby_ui_prompts_batch.txt`, `docs/combat_modal_prompts_batch.txt`, `docs/exact_lobby_parts_batch.txt`: Các bộ prompt UI đã dùng

### Assets trong `assets/raw/`
- **Đã cắt & dùng trong game:** 5 biome `bg_0..4_*.png`, 5 nhân vật cơ bản (`hero_*_sheet.png`), `weapon_staff_evolution.png` (`staff_t1..t5.png`), `weapon_sword_evolution.png` (`sword_t1..t5.png`), `pet_ember_spirit_sheet.png`, `enemy_slime_sheet.png`, `enemy_goblin_sheet.png`, `enemy_skeleton_archer_sheet.png`, `boss_demon_lord_sheet.png`, `vfx_fireball_sheet.png`.
- **Đã lưu raw nhưng CHƯA cắt/gắn vào game:**
  - `vfx_mythic_aura_sheet.png` (dùng được cho Hào quang pixel Bậc 5)
  - `vfx_chain_lightning_sheet.png`
  - `vfx_frost_nova_sheet.png`
  - `vfx_meteor_storm_sheet.png`
  - `vfx_forge_burst_sheet.png`
  - `pet_frost_owl_sheet.png`
  - `prop_forge_anvil_sheet.png`
  - `ui_item_icons_pack.png`
  - `ui_keyboard_kit.png`

---

## 3. Cấu hình Supabase Online Backend
- **Project URL:** `https://athyxpcnsvowvhatxmdx.supabase.co`
- **Publishable Key:** Đã cấu hình sẵn trong `scripts/player_profile.gd` *(tuyệt đối không commit `service_role` key vào repo)*.
- **Bảng hiện có:** `players`
  - Các cột: `id`, `account_name`, `password_hash`, `hero_name`, `hero_class`, `weapon_level`, `weapon_tier`, `total_gold`, `best_wave`, `max_combo`, `updated_at`
  - *(Lưu ý: RLS đang tạm tắt ở giai đoạn dev sớm; trước khi phát hành chính thức cần bật RLS và chuyển logic đập đồ RNG / giao dịch Chợ Đấu Giá sang Supabase RPC/Edge Function).*
- **Google OAuth:**
  - Redirect URI trên Google Cloud Console: `https://athyxpcnsvowvhatxmdx.supabase.co/auth/v1/callback`
  - Local callback listener trong app: `http://127.0.0.1:8765/callback`

---

## 4. Quy tắc bắt buộc khi code tiếp (tránh lỗi cũ)
1. **GDScript Typing:** **KHÔNG** dùng toán tử `:=` khi gán từ `Dictionary`, `Array` hoặc hàm trả về `Variant` (dễ lỗi `Parser Error: Cannot infer the type`). Luôn khai báo kiểu tường minh (`var x: int = ...`, `var s: String = ...`, `var d: Dictionary = ...`).
2. **100% Pixel Art thật:** Mọi nhân vật, vũ khí, hào quang (aura), VFX phải dùng sprite sheet cắt thành `AnimatedSprite2D` (`Nearest` filter). Không dùng hiệu ứng glow/blur hoặc shader giả làm hào quang.
3. **Hướng quay mặt của quái (`scripts/enemy.gd`):**
   - `slime` và `boss`: dùng `_sprite.flip_h = true`
   - `goblin` và `skeleton`: đã lật ngang sẵn khi cắt ảnh nên dùng `_sprite.flip_h = false`
4. **Cắt ảnh Python:** Script trong `tools/` cần `pillow` và `numpy`. Chạy `pip install pillow numpy` trên máy mới nếu cần cắt ảnh.

---

## 5. Tiến độ đã xong & Lộ trình tiếp theo

### Đã hoàn tất
- Core gameplay gõ phím góc nhìn ngang, 5 hệ nhân vật (`mage`, `assassin`, `knight`, `ranger`, `necromancer`), 5 biome chuyển cảnh mượt, chọn skill roguelike, Game Over.
- Đăng nhập/Đăng ký/OAuth Google/BXH đồng bộ Supabase.
- Sảnh chính RPG 5 tab theo giao diện `Image_4`, căn chỉnh thẳng hàng header & icon rail, song ngữ `VI/EN`.
- Tách đủ `staff_t1..t5.png` và `sword_t1..t5.png`; hiển thị vũ khí cho cả 5 hệ trong Sảnh & Chiến đấu.
- Đẩy toàn bộ mã nguồn lên GitHub (`https://github.com/caotranthien/FantasyTyping`).

### Lộ trình tiếp theo
1. **Đợt 1 Asset (Ưu tiên ngay):** Tạo 25 sprite sheet nhân vật **cầm trực tiếp vũ khí theo 5 bậc** từ `docs/hero_weapon_tiers_prompts_batch.txt` → cắt thành 50 strip (`idle`/`attack`), thay thẳng sprite nhân vật trong `lobby.gd` & `arena_view.gd`, rồi ẩn sprite vũ khí rời bay bên cạnh.
2. **Đợt 2 Asset (12 sheet):**
   - 3 hào quang pixel động: `aura_t2_frost`, `aura_t3_fire`, `aura_t4_holy` (bậc 5 dùng `vfx_mythic_aura_sheet.png`).
   - 3 sheet icon vũ khí còn thiếu: `weapon_dagger_evolution`, `weapon_bow_evolution`, `weapon_scythe_evolution`.
   - 5 sheet icon trang bị (T1→T5): `icon_armor_t1_t5`, `icon_helmet_t1_t5`, `icon_boots_t1_t5`, `icon_ring_t1_t5`, `icon_amulet_t1_t5`.
   - 1 sheet icon rune gắn phím: `icon_runes_pack`.
3. **Hệ thống RPG Online dài hạn:**
   - **Max Level 100** với 5 mốc cấp trang bị khớp 5 Tier & 5 Chương: `Lv.1 / Lv.20 / Lv.40 / Lv.65 / Lv.85` (cường hóa tối đa lần lượt `+5 / +8 / +10 / +12 / +15`).
   - **6 ô trang bị** (`Vũ khí`, `Áo giáp`, `Mũ`, `Giày`, `Nhẫn`, `Dây chuyền`) + rớt đồ ngẫu nhiên khác hệ từ quái/Boss + chỉ số phụ.
   - **Chợ Đấu Giá (Supabase):** thêm bảng `player_items` và `auction_listings` + SQL RPC transaction chống dup đồ.
   - **Chế độ giữ chân người chơi:** Tháp Vô Tận có luật dị biến (mù chữ, đứt combo, gõ cụm từ), Boss Thế Giới hàng ngày, 3 Phó Bản nhanh 60s, PvP 1v1 Ghost, Rune gắn trực tiếp lên phím (`A, E, S, T...`).
4. **Hiệu ứng VFX & Âm thanh:** Cắt & tích hợp `vfx_chain_lightning_sheet`, `vfx_frost_nova_sheet`, `vfx_meteor_storm_sheet`, `vfx_forge_burst_sheet`, `pet_frost_owl_sheet` và hệ thống âm thanh/SFX fantasy.
5. **Chỉnh nhẹ UI còn lại:** Làm sạch viền hồng mảnh quanh `emblem_assassin.png` và tinh chỉnh lại độ nổi chữ nút `CHIẾN ĐẤU`.

---

## 6. Hướng dẫn cài đặt công cụ trên máy tính mới

### 6.1. Link tải & cài đặt từng công cụ
1. **Godot Engine 4.x (Bắt buộc — bản Standard / GDScript, không cần bản .NET):**
   - Windows: https://godotengine.org/download/windows/
   - macOS: https://godotengine.org/download/macos/
   - *(Dự án dùng renderer `GL Compatibility`, chạy tốt cả trên máy không có card rời).*
2. **Git (Bắt buộc để tải & đồng bộ code):**
   - Tải tại: https://git-scm.com/downloads
   - Khi cài trên Windows, giữ mặc định và đảm bảo có tích **Git Credential Manager** để tự mở trình duyệt đăng nhập GitHub khi push.
   - Sau khi cài, mở PowerShell/Terminal cấu hình tên & email 1 lần:
     ```powershell
     git config --global user.name "caotranthien"
     git config --global user.email "email-github-cua-ban@gmail.com"
     ```
3. **Python 3 (Tùy chọn — chỉ cần khi chạy script cắt ảnh trong `tools/*.py`):**
   - Tải tại: https://www.python.org/downloads/
   - Khi cài trên Windows, nhớ tích ô **`Add python.exe to PATH`**.
   - Cài thư viện xử lý ảnh:
     ```powershell
     pip install pillow numpy
     ```
4. **Code Editor (Tùy chọn):**
   - Có thể sửa code trực tiếp trong Godot Editor, hoặc dùng **VS Code**: https://code.visualstudio.com/ kèm extension `godot-tools`.

### 6.2. Tải source về & chạy lần đầu
```powershell
git clone https://github.com/caotranthien/FantasyTyping.git
cd FantasyTyping
```
- Mở **Godot 4** → bấm **Import** → chọn file `project.godot` trong thư mục `FantasyTyping` → bấm **Import & Edit**.
- Chờ vài giây để Godot tự dựng lại thư mục cache `.godot/` → bấm **F5** để chạy game.

### 6.3. Quy trình đồng bộ code giữa 2 máy
```powershell
# Trước khi bắt đầu làm việc
git pull

# Sau khi làm xong
git add -A
git commit -m "mo ta thay doi"
git push
```

---

## 7. Link quản trị Server / Cloud & Xử lý lỗi thường gặp

### 7.1. Link các trang dịch vụ đang dùng
- **GitHub Repository:** https://github.com/caotranthien/FantasyTyping
- **Supabase Dashboard:** https://supabase.com/dashboard
  - **Project URL:** `https://athyxpcnsvowvhatxmdx.supabase.co`
  - **Publishable Key:** Đã gắn sẵn trong `scripts/player_profile.gd` (không cần nhập lại khi đổi máy; tuyệt đối **không** commit `service_role` key).
  - **Mục cần nhớ trên Dashboard:**
    - `Table Editor` → bảng `players` (xem/chỉnh dữ liệu người chơi, sau này thêm `player_items`, `auction_listings`).
    - `Authentication` → `Providers` → `Google` (bật/tắt OAuth).
- **Google Cloud Console (OAuth):** https://console.cloud.google.com/apis/credentials
  - **Authorized redirect URIs:** `https://athyxpcnsvowvhatxmdx.supabase.co/auth/v1/callback`
  - **Local callback trong game:** `http://127.0.0.1:8765/callback`
  - *(Đã cấu hình trên cloud, đổi máy KHÔNG cần cấu hình lại trừ khi đổi Client ID / Secret).*

### 7.2. Xử lý lỗi thường gặp khi mới chuyển máy
- **Godot báo thiếu asset / ảnh chưa hiện:** Đợi thanh tiến trình import góc dưới bên phải chạy xong (lần đầu mở sau khi `git clone` Godot sẽ tự tái tạo `.godot/`).
- **Bấm Đăng nhập Google bị Windows Firewall hỏi quyền:** Chọn **Allow access** (chỉ cho phép *Private networks*) để game mở cổng local `127.0.0.1:8765` nhận token đăng nhập trả về.
- **Chạy `python` báo không tìm thấy lệnh:** Chưa tích `Add python.exe to PATH` khi cài Python (hoặc dùng `py -m pip install pillow numpy` / `py tools/process_assets.py`).
- **Tạo/chỉnh đường dẫn trong `tools/*.py`:** Một số script cắt ảnh có biến `SRC_DIR` trỏ tới thư mục `Downloads` của máy cũ — nhớ sửa lại `SRC_DIR` cho đúng thư mục ảnh trên máy mới trước khi chạy.
- **Không cần tạo lại database trên máy mới:** Vì game kết nối thẳng tới Supabase online nên chỉ cần có mạng là đăng nhập, BXH và lưu cloud hoạt động ngay.

---

## 8. Hướng dẫn Build Android APK gọn nhẹ (KHÔNG cần Android Studio)

Tiết kiệm ~10 GB ổ cứng — chỉ cần **OpenJDK 17** (~180 MB) + **Android Command-line Tools** (~150 MB):

1. **Cài OpenJDK 17 (Temurin 17 LTS):**
   - Tải `.msi` tại: https://adoptium.net/temurin/releases/?version=17&os=windows&arch=x64
   - Hoặc cài nhanh bằng 1 dòng PowerShell:
     ```powershell
     winget install EclipseAdoptium.Temurin.17.JDK
     ```
2. **Tải riêng Android Command-line Tools:**
   - Vào https://developer.android.com/studio#command-line-tools-only → tải bản Windows `.zip`.
   - Giải nén vào đúng đường dẫn: `C:\Android\cmdline-tools\latest\` *(bên trong có `bin\sdkmanager.bat`)*.
3. **Tải đúng 3 gói Android tối thiểu** *(chạy PowerShell, gõ `y` chấp nhận license)*:
   ```powershell
   C:\Android\cmdline-tools\latest\bin\sdkmanager.bat --sdk_root=C:\Android "platform-tools" "build-tools;34.0.0" "platforms;android-34"
   ```
4. **Tạo `debug.keystore` (1 lần duy nhất):**
   ```powershell
   keytool -keyalg RSA -genkeypair -alias androiddebugkey -keypass android -keystore debug.keystore -storepass android -dname "CN=Android Debug,O=Android,C=US" -validity 9999 -deststoretype pkcs12
   ```
5. **Khai báo trong Godot 4 & Xuất APK:**
   - **Editor → Manage Export Templates → Download and Install**.
   - **Editor → Editor Settings → Export → Android**:
     - `Java SDK Path`: `C:\Program Files\Eclipse Adoptium\jdk-17...`
     - `Android SDK Path`: `C:\Android`
     - `Debug Keystore`: trỏ tới file `debug.keystore`
   - **Project → Export → Add... → Android**:
     - Package Name: `com.munjo.fantasytyping` · App Name: `Fantasy Typing`
     - Launcher Icon (`192×192`): `res://assets/icon.png`
     - Permissions: tích **`Internet`**, **`Access Network State`**, **`Vibrate`**
   - Bấm **Export Project...** → lưu thành `FantasyTyping.apk` *(không commit file `.apk` lên Git)*.

---

## 9. Cập nhật Database Quan Hệ v2 (`docs/supabase_schema_v2.sql`)
- Đã chạy và nối API hoàn chỉnh với 4 bảng trên Supabase: `players`, `player_items` (UUID, `is_equipped`, `is_listed`), `player_runes`, và `auction_listings` (sẵn sàng cho Chợ Đấu Giá).
- Toàn bộ nhật ký chi tiết ngày 23/12/2026 xem thêm tại `docs/CHANGES_LOG.md`.
