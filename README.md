<div align="center">

# caelestia-ultra

**Personal Hyprland Desktop Shell for HP Victus 16 · CachyOS**

[![OS](https://img.shields.io/badge/OS-CachyOS-00AA88?style=for-the-badge&logo=archlinux&logoColor=white)](https://cachyos.org)
[![WM](https://img.shields.io/badge/WM-Hyprland-58E1FF?style=for-the-badge&logo=hyprland&logoColor=black)](https://hypr.land)
[![Shell](https://img.shields.io/badge/Shell-Quickshell-9CCBFB?style=for-the-badge&logo=qt&logoColor=black)](https://quickshell.outfoxxed.me)
[![Audio](https://img.shields.io/badge/Sounds-KDE_Ocean-1D99F3?style=for-the-badge&logo=kde&logoColor=white)](https://invent.kde.org/plasma/ocean-sound-theme)
[![License](https://img.shields.io/badge/License-GPL--3.0-D3BFE6?style=for-the-badge)](./LICENSE)

*Fork độc lập của `caelestia-shell`, được tinh gọn và cá nhân hoá hoàn toàn cho workflow trên **HP Victus 16** chạy **CachyOS + Hyprland + PipeWire**.*

</div>

---

## Tổng quan hệ thống

| Thành phần | Chi tiết |
| :--- | :--- |
| **Thiết bị** | HP Victus 16 (`16-e0xxx`) |
| **CPU** | AMD Ryzen 7 5800H with Radeon Graphics |
| **GPU** | AMD Radeon Vega (iGPU) + NVIDIA GeForce RTX 3050 Ti Mobile (dGPU) |
| **Hệ điều hành** | CachyOS (Arch Linux) |
| **Compositor** | Hyprland (Wayland) |
| **Desktop Shell** | Quickshell + C++ Qt6/QML Plugin (`Caelestia.*`) |
| **Audio Stack** | PipeWire + WirePlumber + `ocean-sound-theme` (KDE Plasma 6) |

---

## Điểm nổi bật & Tuỳ biến riêng

### 1. Giao diện & Bố cục tuỳ chỉnh
- **Bottom Taskbar:** Thanh bar được chuyển xuống mép dưới màn hình cùng các chỉnh sửa riêng cho workspaces, active window, clock, tray, status icons và popouts.
- **Top-Right Quick Toggles (Utilities):** Panel Utilities (`Keep awake`, `Screen recorder`, `Quick toggles`) được dời lên **góc trên bên phải**, trượt mượt từ mép trên xuống, bo góc độc lập khỏi sidebar và kích hoạt nhanh khi rê chuột vào góc trên phải hoặc bấm phím tắt.
- **Blur Controller:** Tuỳ biến điều khiển hiệu ứng blur mượt theo trạng thái cửa sổ và drawers.

### 2. Hệ thống âm thanh hiệu ứng đầy đủ (`ocean-sound-theme`)
- **Service tập trung (`services/Sounds.qml`):**
  - Phát bất đồng bộ hoàn toàn qua `pw-play` (`--media-role Notification`), không block UI thread, xử lý chuẩn dấu thập phân `LC_NUMERIC=C` trên locale tiếng Việt.
  - Tự động index `/usr/share/sounds/<theme>/stereo/` vào lookup map O(1) và tự **fallback chuẩn XDG** sang `/usr/share/sounds/freedesktop/stereo/` nếu theme thiếu file (như `screen-capture.oga`).
  - **Startup Guard (`2000 ms`):** Chặn toàn bộ tiếng thừa khi shell mới khởi động và load trạng thái ban đầu của pin, âm lượng, thiết bị hay thông báo cũ.
  - **Debounce / Cooldown theo từng nhóm:** Chống kêu chồng chéo khi giữ phím tăng/giảm âm lượng hoặc nhiều thông báo/sự kiện USB tới cùng lúc.
  - Tích hợp sẵn theo dõi thiết bị ngoại vi qua `udevadm monitor` (USB + sound, lọc bỏ sub-event `usb_interface`), Bluetooth (`Connected` ↔ `Disconnected`) và Screen Recorder (`start` / `stop`).
- **Cấu hình trực tiếp trong `Caelestia.Config` + Nexus UI:**
  - Mở **Nexus → Audio → Sound effects** để bật/tắt tổng, chọn theme âm thanh đã cài, chỉnh âm lượng hiệu ứng (có preview tức thì), nghe thử `theme-demo` và bật/tắt riêng từng nhóm sự kiện.
- **Đồng bộ app desktop:** Tự động cấu hình `gtk-sound-theme-name=ocean` và `gtk-enable-event-sounds=1` cho cả GTK3 và GTK4.

<details>
<summary><b>Xem bảng mapping chi tiết toàn bộ sự kiện âm thanh</b></summary>

| Nhóm | Sự kiện | File `.oga` | Cooldown | Vị trí hook |
| :--- | :--- | :--- | :---: | :--- |
| **Notifications** | Urgency `Low` | `dialog-information.oga` | 250 ms | `services/Notifs.qml` *(tôn trọng DND & transient)* |
| **Notifications** | Urgency `Normal` | `message-new-instant.oga` | 250 ms | `services/Notifs.qml` |
| **Notifications** | Urgency `Critical` | `dialog-error-critical.oga` | 250 ms | `services/Notifs.qml` |
| **Audio** | Đổi âm lượng output | `audio-volume-change.oga` | 80 ms | `services/Audio.qml` *(bỏ qua khi mute/startup)* |
| **Power / Battery** | Cắm sạc / Rút sạc | `power-plug.oga` / `power-unplug.oga` | 500 ms | `daemons/BatteryMonitor.qml` |
| **Power / Battery** | Pin yếu / Pin cạn | `battery-low.oga` / `battery-caution.oga` | 2000 ms | `daemons/BatteryMonitor.qml` |
| **Power / Battery** | Pin đầy (`FullyCharged`) | `battery-full.oga` | 5000 ms | `daemons/BatteryMonitor.qml` |
| **Devices** | Cắm / Rút USB, Sound, Bluetooth | `device-added.oga` / `device-removed.oga` | 500 ms | `services/Sounds.qml` (`udevadm` + `Bluetooth`) |
| **Session / Lock** | Khởi động shell (login) | `desktop-login.oga` | 5000 ms | `shell.qml` |
| **Session / Lock** | Logout / Shutdown / Reboot | `desktop-logout.oga` | 1000 ms | `modules/session/Content.qml` |
| **Session / Lock** | Khoá / Mở khoá màn hình | `service-logout.oga` / `service-login.oga` | 500 ms | `modules/lock/Lock.qml` |
| **Session / Lock** | Sai mật khẩu / Lỗi PAM | `dialog-warning-auth.oga` | 400 ms | `modules/lock/Pam.qml` |
| **Capture** | Chụp ảnh màn hình xong / lỗi | `screen-capture.oga` *(fallback)* / `outcome-failure.oga` | 300 ms | `modules/overlays/CaptureOverlay.qml` |
| **Capture** | Quay màn hình bắt đầu / dừng | `service-login.oga` / `completion-success.oga` | 400 ms | `services/Sounds.qml` (`Recorder`) |

</details>

---

## Cài đặt & Build nhanh (CachyOS)

### Yêu cầu gói hệ thống
- `quickshell-git`, `caelestia-cli`, `ocean-sound-theme`, `pipewire` (`pw-play`)
- `cmake`, `ninja`, `qt6-base`, `qt6-declarative`, `qt6-multimedia`, `qt6-shadertools`, `qt6-m3shapes-git`
- `ddcutil`, `brightnessctl`, `libcava`, `networkmanager`, `lm_sensors`, `aubio`, `libqalculate`, `power-profiles-daemon`, `swappy`

### Cài đặt / Cập nhật chỉ với 1 lệnh

```bash
git clone https://github.com/hbtungg/caelestia-ultra.git ~/Caelestia
cd ~/Caelestia
./install.sh
```

[`install.sh`](./install.sh) tự động thực hiện trọn gói:
1. Kiểm tra & cài đặt `ocean-sound-theme` nếu chưa có.
2. Cấu hình CMake + Ninja (`build/`), biên dịch các C++ QML module (`Caelestia.*`) và cài vào `/usr/lib/qt6/qml/Caelestia` + `~/.config/quickshell/caelestia`.
3. Đồng bộ `gtk-sound-theme-name=ocean` và `gtk-enable-event-sounds=1` cho `~/.config/gtk-3.0/settings.ini` & `~/.config/gtk-4.0/settings.ini`.
4. Khởi động lại sạch sẽ daemon `qs -c caelestia -n -d`.

---

## Cấu hình âm thanh (`shell.json`)

Toàn bộ thiết lập có thể chỉnh trực tiếp trên UI (**Nexus → Audio → Sound effects**) hoặc sửa trong `~/.config/caelestia/shell.json`:

<details>
<summary><b>Ví dụ cấu hình mặc định trong <code>~/.config/caelestia/shell.json</code></b></summary>

```json
{
  "sounds": {
    "enabled": true,
    "theme": "ocean",
    "volume": 0.7,
    "notifications": true,
    "transientNotifications": false,
    "volumeChange": true,
    "power": true,
    "devices": true,
    "session": true,
    "screenshot": true
  }
}
```

</details>

---

## Lệnh quản lý & Kiểm tra nhanh

```bash
# Khởi động lại shell
qs -c caelestia kill; sleep 0.5; qs -c caelestia -n -d

# Kiểm tra danh sách sound theme đã nhận diện
qs -c caelestia ipc call sounds listThemes

# Phát thử từng âm thanh hiệu ứng qua IPC
qs -c caelestia ipc call sounds play theme-demo
qs -c caelestia ipc call sounds play power-plug
qs -c caelestia ipc call sounds play device-added
qs -c caelestia ipc call sounds play screen-capture

# Kiểm tra âm thanh thông báo theo urgency
notify-send -u low "Low" "Thông báo mức thấp"
notify-send -u normal "Normal" "Thông báo bình thường"
notify-send -u critical "Critical" "Cảnh báo quan trọng"
```

---

## Cấu trúc thư mục

```text
.
├── assets/         # Font, icon, PAM config, media
├── components/     # UI primitives, controls, annotation, file dialog
├── daemons/        # BatteryMonitor, BlurController, GameMode, Idle, Shortcuts, IPC
├── modules/        # bar, drawers, dashboard, launcher, lock, nexus, overlays, session, sidebar, utilities
├── plugin/         # C++ Qt6/QML modules (Caelestia.Config, Services, Models, Blobs, Scheme, ...)
├── services/       # Audio, Brightness, Hypr, Nmcli, Notifs, Players, Sounds, VPN, Weather
├── utils/          # Icons, Images, Paths, Strings, Searcher
├── CMakeLists.txt  # Build & install C++ plugin + QML shell
├── install.sh      # Script build, install, sync GTK & restart shell
└── shell.qml       # Entrypoint của Quickshell
```

---

<div align="center">

*Built upon [caelestia-dots/shell](https://github.com/caelestia-dots/shell) · Licensed under [GPL-3.0](./LICENSE)*

</div>
