# Nhật ký thay đổi — Fantasy Typing

## Phiên làm việc: 22–23/12/2026

### 1. Đồng nhất toàn bộ Font chữ & cải thiện độ nét
- **Đồng nhất 1 font duy nhất:** `res://assets/fonts/BeVietnamPro-Bold.ttf` cho toàn bộ game.
- `scripts/lobby.gd`: Gỡ override `Lora-Bold.ttf` ở nút `CHIẾN ĐẤU`.
- `scripts/arena_view.gd`: Đổi chữ `ADVANCING` và popup sát thương từ `ThemeDB.fallback_font` sang `BeVietnamPro-Bold.ttf`, thêm viền tối (`draw_string_outline`) để dễ đọc trên mọi nền biome.
- `assets/fonts/BeVietnamPro-Bold.ttf.import`: Chỉnh `oversampling=2.0` và `hinting=1` để chữ cỡ nhỏ hiển thị sắc nét hơn.

### 2. Cấu hình xuất Android APK, tên game & Logo app
- `project.godot`:
  - Đổi tên game có dấu cách: `config/name="Fantasy Typing"`.
  - Bật nén texture mobile: `textures/vram_compression/import_etc2_astc=true`.
  - Khóa màn hình dọc trên Android: `window/handheld/orientation=1` (Portrait).
  - Đổi màu nền clear color sang tối (`#0d0a16`) tránh lộ nền xám.
- `export_presets.cfg`:
  - Bật quyền mạng `permissions/internet=true` và `permissions/access_network_state=true` (sửa lỗi không kết nối đăng nhập Supabase trên điện thoại).
  - Đặt `package/name="Fantasy Typing"`, `launcher_icons/main_192x192="res://assets/icon.png"`, `splash_screen/icon="res://assets/munjo_logo.png"`.
- `assets/icon.png`: Logo app pixel-art mới (`512×512 px`).

### 3. Responsive cho mọi dòng điện thoại (16:9 → 21:9)
- `scenes/start_screen.tscn`, `scenes/lobby.tscn`, `scenes/main.tscn`: Chuyển root node sang `Full Rect` (`anchors_preset = 15`) để hình nền phủ kín màn hình dài, hết khoảng xám dưới đáy.
- `scripts/lobby.gd`: Neo thanh 5 tab dưới cùng (`Tướng / Túi / Sảnh / Rèn / Shop`) bằng `PRESET_BOTTOM_WIDE` để luôn dính sát đáy màn hình.
- `scripts/main.gd`: Thêm `_apply_responsive_layout()` neo **Bàn phím Pixel** xuống sát đáy (`vh - 210`), giữ **Top HUD** ở đỉnh và căn giữa **Đấu trường (`ArenaView`)** vào khoảng giữa (sửa lỗi bàn phím nhảy lên đỉnh trên điện thoại).

### 4. Hệ thống Nhạc nền (BGM)
- Thêm 3 file nhạc từ Suno vào `assets/audio/bgm/`:
  - `bgm_lobby.mp3` (Màn hình Start & Sảnh chính)
  - `bgm_combat.mp3` (Chiến đấu thường)
  - `bgm_boss.mp3` (Đợt Boss)
- Tạo autoload `scripts/audio_manager.gd` (đăng ký `AudioManager` trong `project.godot`): tự động lặp vô hạn (`loop = true`) và fade-in mượt khi chuyển bài.
- Gắn tự động phát trong `scripts/start_screen.gd`, `scripts/lobby.gd`, và `scripts/main.gd`.

### 5. Màn hình Intro nhà sản xuất MunJo + Màn hình Loading
- Tạo logo studio `assets/munjo_logo.png` trên nền đen tối (`#08080c`).
- Tạo `scenes/splash_screen.tscn` & `scripts/splash_screen.gd`:
  1. Hiện logo **MunJo** (`fade in` → giữ → `fade out`).
  2. Chuyển sang màn hình **Loading** với logo **Fantasy Typing** + thanh tiến độ `0% → 100%` trong lúc tải ngầm `start_screen.tscn`.
- `project.godot`: Đặt `run/main_scene="res://scenes/splash_screen.tscn"`, tắt hình Godot mặc định (`boot_splash/show_image=false`, nền đen `#08080c`).

---

### Lưu ý khi push & pull trên máy công ty
- Không nên commit file `FantasyTyping.apk` và `FantasyTyping.apk.idsig` lên Git (file build nặng).
- Khi pull về máy công ty, mở Godot Editor để tự reimport các asset mới (`icon.png`, `munjo_logo.png`, `assets/audio/bgm/*.mp3`, `BeVietnamPro-Bold.ttf`).

---

## Phiên làm việc: 23/12/2026 (Máy công ty)

### 1. Bộ Asset mới & Tách ảnh tự động
- **Intro MunJo mới (`assets/munjo_logo.png`):** Xóa sạch dấu sao Gemini, thay logo MunJo Studios sắc nét (`1024×1024`).
- **Nút Chiến Đấu song ngữ (`exact_battle_btn_vi.png`, `exact_battle_btn_en.png`):** Tách từ 1 ảnh chung, gắn `TextureButton` tự đổi theo ngôn ngữ `VI/EN`.
- **Bộ khung UI Pixel-art (`ui_section_ribbon.png`, `ui_stat_tile_frame.png`, `ui_info_box_frame.png`):** Áp dụng đồng bộ cho biển tiêu đề 4 tab, tab Tướng, tab Túi, Lò rèn, Popup chi tiết và màn Game Over.
- **Gói B (`tools/process_goi_b.py` → 109 PNG):**
  - `75` icon trang phục riêng 5 hệ (`assets/sprites/gear/{cls}_{helmet,armor,boots}_t1..t5.png`), `10` phụ kiện (`ring_t1..t5`, `amulet_t1..t5`).
  - `15` icon vũ khí 3 hệ còn thiếu (`dagger_t1..t5`, `bow_t1..t5`, `scythe_t1..t5`).
  - `6` viên Rune (`assets/sprites/runes/rune_*.png`) + `3` hào quang pixel động (`aura_t2_frost`, `aura_t3_fire`, `aura_t4_holy`).
- **Gói A (`tools/process_goi_a.py` → 50 strip `72×72`):**
  - Cắt đủ `25` bộ nhân vật cầm thẳng vũ khí (`5 hệ × 5 bậc`, 4 frame `idle` + 6 frame `attack`) bằng thuật toán đường cắt uốn lượn `min_seam_x`; ẩn sprite vũ khí rời bay bên cạnh.
- **Bộ VFX Skill & Rune (`tools/process_vfx_skills.py` → 17 strip):**
  - Skill nổ riêng 5 hệ (`vfx_skill_*`), hiệu ứng 5 Rune (`vfx_rune_*`), hào quang cường hóa (`vfx_enhance_*`), vệt chém (`vfx_slash_*`).
- **Xóa dấu sao Gemini** trên toàn bộ 5 nền map chiến đấu (`bg_0..4`), nền Sảnh (`exact_bg_courtyard.png`) và nền Start (`bg_title_screen.png`).
- **3 Rương Shop (`chest_common/epic/mythic.png`) + Vòng Quay Gem 8 ô tròn (`shop_gem_wheel.png`) + Kim quay Ruby (`shop_wheel_pointer.png`).**

### 2. Nâng cấp Gameplay, UI & Cân bằng
- **Sửa lỗi hiển thị:** Khắc phục mất 5 icon tab đáy (`_switch_tab` tọa độ cục bộ), bỏ vạch vàng ngang phía trên thanh tab, căn giữa lại Header (tên, CP, vàng, gem), ô Chương, và 9-patch trong tab Tướng.
- **Khóa hệ nhân vật:** Bỏ nút `ĐỔI HỆ / TẠO LẠI` (muốn chơi hệ khác cần tạo tài khoản mới).
- **Bàn phím Pixel (`scripts/pixel_keyboard.gd`):** Bỏ nút xóa `⌫`, tăng kích thước phím (`33/36/44 × 46px`, chữ `17px`), thêm rung phản hồi `Input.vibrate_handheld(18)`, tự tô màu phím & gắn icon khi có Rune đang gắn.
- **Lực Chiến (CP) & Cấu trúc 10 Ải / Chương (`scripts/main.gd`):**
  - CP tăng trực tiếp sát thương mỗi từ (`1 + CP/450`), tỷ lệ Chí mạng `x2` (tối đa `35%`), thưởng `+HP` và tốc độ sạc ULT.
  - Mỗi Chương gồm **10 Ải** (Mini-Boss Ải 5, Boss Chương Ải 10); hạ Boss Ải 10 tự mở khóa Chương tiếp theo (`unlocked_chapter`, không cho nhảy cóc).
- **Ải Đặc Biệt (Khe Nứt Cổ Ngữ) & 5 Rune cố định (`scripts/main.gd`, `scripts/enemy.gd`):**
  - Gỡ drop Rune khỏi quái thường; mỗi tài khoản có mốc ẩn `(secret_rift_biome, secret_rift_wave)` + tỷ lệ `2.5%` khi `Combo ≥ 15`.
  - Boss Ải Đặc Biệt có 1 trong 5 cơ chế ngẫu nhiên: `mirror` (đảo ngược từ), `phantom` (ẩn chữ sau 1.5s), `nomiss` (gõ sai phản đòn), `speed` (tốc độ `1.5×`), `summon` (triệu hồi quái).
  - 5 Rune cố định phím (`A/E/S/I/O`) có tỷ lệ kích hoạt riêng và hiệu ứng VFX pixel thật.
- **Hệ thống Level (`1→100`), Kho đồ lưới 4 cột & Shop 3 Rương + Vòng Quay Gem:**
  - Mốc mặc đồ theo Level (`T1: Lv.1, T2: Lv.20, T3: Lv.40, T4: Lv.65, T5: Lv.85`), bấm đồ xem chi tiết để **Trang bị / Tháo / Bán** (T4/T5 bán nhận cả Vàng & Kim Cương).
  - Shop chọn 3 loại Rương (`30/80/180 GEM`); khi thiếu Gem mới hiện popup mở **Vòng Quay Gem xoay thật** (tối đa 3 lượt/ngày, tỷ lệ giảm dần `34% → 0.5%`).

### 3. Database Quan Hệ Supabase (`docs/supabase_schema_v2.sql`)
- Tách chuẩn hóa thành 4 bảng có khóa ngoại & index: `players`, `player_items`, `player_runes`, `auction_listings`.
- Nối hoàn chỉnh REST API `fetch_cloud_inventory`, `cloud_add_item`, `cloud_equip_item`, `cloud_unequip_slot`, `cloud_delete_item`, `fetch_cloud_runes`, `cloud_upsert_rune` trong `scripts/player_profile.gd`.

---

## Phiên làm việc: 23–24/12/2026 (Tối)

### 1. Bàn phím Pixel tự động nhận diện máy & Rung phản hồi
- `scripts/pixel_keyboard.gd` & `scripts/main.gd`:
  - Tự động nhận diện điện thoại vs PC và co giãn chiều cao bàn phím (`210px` / `226px` / `242px`) + tự chừa vùng thanh vuốt đáy (`DisplayServer.get_display_safe_area()`).
  - Bố cục QWERTY chuẩn Gboard/iOS (chiều rộng phím đồng đều `33px` cả 3 hàng, lệch nửa phím).
  - Thêm bong bóng phóng to chữ cái khi chạm (Key Preview Popup `0.14s`).
  - Tự động bật rung phản hồi `Input.vibrate_handheld(16)` trên điện thoại; bật `permissions/vibrate=true` trong `export_presets.cfg`.

### 2. Nâng cấp Chiến đấu, Đăng nhập & Tab Túi kiểu Diablo
- **Sửa lệch vị trí VFX Skill/Rune (`scripts/main.gd`):** Đổi `_spawn_vfx()` sang `_projectiles_container.add_child(vfx)` để hiệu ứng nổ chính xác ngay tại vị trí quái trên mọi màn hình.
- **Nút Tạm dừng (`||`) & Popup Tiếp tục / Thoát (`scripts/main.gd`):** Dùng giao diện pixel-art có sẵn (`$ModalLayer/ModalBox`, `btn_gold.png`, `btn_slate.png`), hỗ trợ nút Back Android, đóng băng trận đấu (`get_tree().paused = true`).
- **Bỏ màn hình nâng cấp `WAVE CLEAR / Chọn 1 nâng cấp` (`scripts/main.gd`):** Xong đợt quái chuyển thẳng sang di chuyển tới đợt tiếp theo cho mượt nhịp.
- **Đăng nhập gọn & Tự động đăng nhập (`scripts/start_screen.gd`):** Bỏ 3 nút `TIẾP TỤC`, `KHÁCH`, `🏆 RANK`; tài khoản đã đăng nhập lần đầu sẽ tự động vào thẳng Sảnh ở các lần mở game sau.
- **Tab Túi kiểu Diablo (`scripts/lobby.gd`, `scripts/player_profile.gd`):**
  - Bố cục Paper-Doll: Nhân vật động đứng trên bệ vòng tròn ma pháp (`inv_hero_pedestal.png`), 3 ô trái (`Mũ / Áo / Giày`) + 3 ô phải (`Vũ Khí / Dây Chuyền / Nhẫn`) với 6 khung bóng mờ (`inv_slot_*.png`), thanh 5 ổ Cổ Ngữ lục giác (`inv_rune_bar.png`).
  - Cho phép **Tháo đồ** mọi bậc (kể cả T1) về túi đồ; bỏ nhãn `T1`/`+6` đè trên ô; phóng to icon lấp đầy ô (vũ khí zoom nửa đầu chéo 42°).
  - Thêm **phát sáng viền & nền ô theo 5 bậc hiếm (`T1 → T5`)** cho cả ô đang mặc và lưới túi đồ.
  - Thay khung phẳng trong Popup Chi tiết sang khung pixel-art thật (`ui_stat_tile_frame.png`, `ui_info_box_frame.png`) và căn thoáng chữ.
- **Cập nhật & làm sạch Asset:**
  - Thay mới **75 icon trang phục chuẩn vuông 1:1** (`Mũ / Áo / Giày` T1–T5 cho đủ 5 hệ) và lưu bộ prompt chuẩn vào `docs/gear_vibrant_prompts_batch.txt`.
  - Khử sạch viền tím/hồng JPEG trên **92 file Gear/Inv**, **63 file UI**, **60 sprite nhân vật**; xóa sạch dấu sao Gemini trên `ui_login_panel.png`, `ui_leaderboard_frame.png` và `rail_tower.png`.

---

## Hướng dẫn Build & Cài APK lên điện thoại Android (Godot 4.8)

### 1. Công cụ cần cài (1 lần duy nhất, KHÔNG cần Android Studio)
1. **Java JDK 17:**
   ```powershell
   winget install EclipseAdoptium.Temurin.17.JDK
   ```
2. **Android Command-line Tools:**
   - Tải tại: https://developer.android.com/studio#command-line-tools-only (bản Windows `.zip`).
   - Giải nén vào `C:\Users\<TenMay>\AppData\Local\Android\Sdk\cmdline-tools\latest\` (chứa `bin\sdkmanager.bat`).
   - Chạy lệnh tải gói SDK cho Godot 4.8:
     ```powershell
     cmd /c "`"$env:LOCALAPPDATA\Android\Sdk\cmdline-tools\latest\bin\sdkmanager.bat`" --sdk_root=`"$env:LOCALAPPDATA\Android\Sdk`" `"platform-tools`" `"build-tools;36.1.0`" `"platforms;android-36`""
     ```
3. **Tạo Debug Keystore (1 lần):**
   ```powershell
   & "C:\Program Files\Eclipse Adoptium\jdk-17.0.21.10002-hotspot\bin\keytool.exe" -keyalg RSA -genkeypair -alias androiddebugkey -keypass android -keystore "$env:USERPROFILE\.android\debug.keystore" -storepass android -dname "CN=Android Debug,O=Android,C=US" -validity 9999 -deststoretype pkcs12
   ```

### 2. Cấu hình trong Godot Editor & Xuất `.apk`
1. **Editor → Manage Export Templates → Download and Install** (tải bộ template `4.8.stable`).
2. **Editor → Editor Settings → Export → Android:**
   - `Java SDK Path`: `C:\Program Files\Eclipse Adoptium\jdk-17...`
   - `Android SDK Path`: `C:\Users\<TenMay>\AppData\Local\Android\Sdk`
   - `Debug Keystore`: `C:\Users\<TenMay>\.android\debug.keystore` (`androiddebugkey` / `android`)
3. **Project → Export → Add... → Android:**
   - `App Name`: `Fantasy Typing` · `Launcher Icon (192x192)`: `res://assets/icon.png` · `Splash Icon`: `res://assets/munjo_logo.png`
   - **Permissions:** tích **`Internet`**, **`Access Network State`**, **`Vibrate`**.
   - *(Trong `project.godot` đã bật sẵn `window/handheld/orientation=1` (khóa dọc) và `textures/vram_compression/import_etc2_astc=true`)*.
4. Bấm **Export Project...** → lưu `FantasyTyping.apk` (tích **Export With Debug**) → gửi sang điện thoại Android và cho phép *Cài đặt từ nguồn không xác định* để cài chơi thử.
