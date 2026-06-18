# Hướng dẫn cài đặt Popcorn Series

## Android

### Cách 1: Tải APK trực tiếp

1. Mở link GitHub Releases trên điện thoại
2. Tải file `.apk` mới nhất
3. Mở file → Cho phép cài đặt từ nguồn không xác định
4. Mở app → Nhấn "Thêm nguồn" → Dán URL JSON feed

### Cách 2: Cài qua Obtainium (tự động cập nhật)

1. Cài [Obtainium](https://obtainium.imranr.dev/)
2. Thêm URL GitHub repo → App tự động check bản mới

---

## iOS

### Yêu cầu
- iPhone/iPad chạy iOS 15.0+
- Apple ID (miễn phí)
- Máy tính Windows/Mac

### Các bước cài (AltStore)

**Bước 1: Cài AltStore trên máy tính**
- Windows: Tải [AltServer](https://altstore.io) → Giải nén → Chạy `AltServer.exe`
- Mac: Tải AltServer → Kéo vào Applications

**Bước 2: Kết nối iPhone với máy tính**
- Cắm iPhone qua USB
- Trust this computer trên iPhone

**Bước 3: Cài AltStore lên iPhone**
- Windows: Click AltServer icon trong system tray → Install AltStore → Chọn iPhone
- Mac: Click AltServer icon trên menu bar → Install AltStore → Chọn iPhone
- Nhập Apple ID + password (dùng **app-specific password** nếu có 2FA)

**Bước 4: Tải IPA + Cài vào AltStore**
- Tải file `.ipa` từ GitHub Releases vào máy tính
- Mở AltStore trên iPhone → My Apps tab
- Nhấn + (góc trên bên trái) → Chọn file IPA
- Đợi AltStore sign + install

**Bước 5: Sử dụng**
- App sẽ tự động refresh signature mỗi 7 ngày (miễn là iPhone cùng WiFi với máy tính có AltServer chạy)
- Mở app → Thêm nguồn → Dán URL JSON feed

---

## Thêm nguồn phim

1. Mở app
2. Nhấn icon "+" trên thanh công cụ
3. Dán URL JSON feed (ví dụ: `https://raw.githubusercontent.com/.../feed.json`)
4. Nhấn "Thêm nguồn"
5. App sẽ load danh sách series
6. Chọn series → Chọn tập → Xem

---

## Tự build từ source

```bash
git clone https://github.com/shikaku888/popcorn_series.git
cd popcorn_series
flutter pub get

# Android
flutter build apk --release

# iOS
flutter build ios --release --no-codesign
```
