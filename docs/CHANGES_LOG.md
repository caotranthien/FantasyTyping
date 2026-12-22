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
