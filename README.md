# caelestia-ultra

Fork cá nhân của `caelestia-shell` (Quickshell), tuỳ biến riêng cho **HP Victus 16** chạy **CachyOS + Hyprland**.

## Môi trường mục tiêu

- **Máy:** HP Victus 16 (`16-e0xxx`) — AMD Ryzen 7 5800H · Radeon Vega + NVIDIA RTX 3050 Ti Mobile
- **OS:** CachyOS (Arch-based)
- **Compositor / Shell:** Hyprland · Quickshell · PipeWire

## Các tuỳ chỉnh chính

- **Bottom Taskbar & Blur Controller:** Taskbar nằm mép dưới màn hình, tuỳ biến hiệu ứng blur và các thành phần bar/workspaces.
- **Top-Right Quick Toggles (Utilities):** Chuyển panel Utilities / Quick Toggles lên góc trên bên phải, trượt mượt từ mép trên xuống, tách độc lập khỏi sidebar.
- **Hệ thống âm thanh hiệu ứng (`ocean-sound-theme`):**
  - Service tập trung `services/Sounds.qml` dùng `pw-play` bất đồng bộ (hỗ trợ fallback XDG sang `freedesktop`, startup guard, debounce/cooldown riêng từng loại).
  - Đầy đủ sự kiện: Notifications (theo urgency, tôn trọng DND & transient), Volume change, Nguồn & Pin (cắm/rút sạc, pin yếu/cạn/đầy), Thiết bị (USB/Sound qua `udevadm` + Bluetooth), Session & Lockscreen (login, logout, lock/unlock, PAM fail), Screenshot & Screen recorder.
  - Cấu hình `GlobalConfig.sounds.*` lưu trực tiếp trong `shell.json` + giao diện cài đặt tại **Nexus → Audio → Sound effects**.
  - Đồng bộ `ocean` sound theme cho các app GTK3 & GTK4.

## Cài đặt / Build lại nhanh

```bash
git clone https://github.com/hbtungg/caelestia-ultra.git ~/Caelestia
cd ~/Caelestia
./install.sh
```

Script [`install.sh`](./install.sh) sẽ tự động:
1. Kiểm tra & cài `ocean-sound-theme` nếu máy chưa có.
2. Cấu hình CMake + Ninja (`build/`), build plugin C++ và cài vào `/usr/lib/qt6/qml/Caelestia` + `~/.config/quickshell/caelestia`.
3. Đồng bộ `gtk-sound-theme-name=ocean` và `gtk-enable-event-sounds=1` cho GTK3/GTK4.
4. Khởi động lại `qs -c caelestia -n -d`.

## Kiểm tra nhanh âm thanh

```bash
qs -c caelestia ipc call sounds listThemes
qs -c caelestia ipc call sounds play theme-demo
notify-send -u normal "Test" "Ocean sound theme"
```

---

*Dựa trên nền tảng [caelestia-dots/shell](https://github.com/caelestia-dots/shell) (GPL-3.0).*
