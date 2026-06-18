# 🍿 Popcorn Series

App xem phim ngắn nhiều tập (Flutter). Forked from [Popcorn](https://github.com/aydozy/popcorn) with added series support, video player, and Telegram storage.

## 🎯 Tính năng

- Xem series với nhiều tập
- Thêm nguồn phim tùy chỉnh (JSON feed)
- Video player mượt (media_kit)
- UI tối giản, đẹp (rose + gold palette)
- Lưu lịch sử xem, yêu thích
- Tìm kiếm series

## 🏗️ Kiến trúc

```
lib/
├── core/              # Theme, DI, Network, Router
├── features/
│   ├── series/        # Series list + episode detail
│   ├── player/        # Video player (media_kit)
│   └── source/        # Add source management
├── shared/            # Shared widgets
└── main.dart
```

## 🚀 Bắt đầu

### Yêu cầu
- Flutter SDK 3.5+
- Dart 3.x

### Cài đặt

```bash
# Clone
git clone https://github.com/shikaku888/popcorn_series.git
cd popcorn_series

# Install dependencies
flutter pub get

# Run
flutter run
```

### Build APK

```bash
flutter build apk --release
```

### Build iOS IPA

```bash
flutter build ios --release --no-codesign
```

## 📦 Cấu trúc JSON feed

Upload file JSON lên GitHub Raw, dùng URL raw làm nguồn:

```json
{
  "title": "Phim AI Hay",
  "version": 1,
  "series": [
    {
      "id": "tay_du_ky_ai",
      "title": "Tây Du Ký AI",
      "cover": "https://example.com/poster.jpg",
      "description": "Tây du ký bản AI...",
      "episodes": [
        { "num": 1, "title": "Tập 1", "url": "file_id_123", "duration": "1:30" },
        { "num": 2, "title": "Tập 2", "url": "file_id_456", "duration": "1:45" }
      ]
    }
  ]
}
```

## 📤 Upload video lên Telegram

```bash
cd scripts
pip install -r requirements.txt

# Chuẩn bị thư mục:
# videos/
#   Ten_Series_1/
#     tap_01.mp4
#     tap_02.mp4
#   Ten_Series_2/
#     tap_01.mp4

python upload.py --channel "@your_channel" --input "./videos" --output "feed.json"
```

## ☁️ Deploy Cloudflare Worker

```bash
cd worker
npm install -g wrangler
wrangler deploy
```

Set biến môi trường trong Cloudflare Dashboard:
- `BOT_TOKEN`: Token Telegram Bot của bạn

App sẽ gọi: `https://worker-url/play/<file_id>` → Worker redirect → Telegram CDN

## 📱 Cài đặt cho user

### Android
1. Tải APK từ GitHub Releases
2. Bật "Cài đặt từ nguồn không xác định"
3. Mở app → Thêm nguồn → Dán URL JSON feed

### iOS (AltStore)
1. Cài AltStore trên máy tính: https://altstore.io
2. Tải IPA từ GitHub Releases
3. Mở AltStore trên iPhone → My Apps → + → Chọn IPA
4. App tự refresh mỗi 7 ngày

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter 3.5+ |
| State | flutter_bloc |
| Routing | go_router |
| DI | get_it |
| Network | dio |
| Storage | hive |
| Player | media_kit |
| Fonts | Google Fonts (Fraunces + Inter) |

## 📄 License

MIT License - based on [Popcorn](https://github.com/aydozy/popcorn) by aydozy
