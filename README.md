# Calendar VN

Ứng dụng lịch Việt đơn giản, hiện đại, hỗ trợ lịch dương + âm, ngày lễ, ghi chú,
đánh dấu ngày quan trọng, chọn hình nền, đổi ngôn ngữ và theme.

## Tính năng
- Xem lịch tháng, vuốt trái/phải để đổi tháng.
- Chọn ngày, hiển thị chi tiết ngày đã chọn.
- Hiển thị lịch dương + âm cùng lúc.
- Ngày lễ Việt Nam (Tết, 30/4, 1/5, 2/9, 8/3, ...).
- Đánh dấu ngày quan trọng, thêm ghi chú theo ngày.
- Thông báo local khi đến ngày quan trọng/ghi chú/ngày lễ.
- Đổi ngôn ngữ Việt/Anh.
- Đổi theme: Hệ thống/Sáng/Tối.
- Chọn hình nền lịch, lưu local.
- UI responsive với `flutter_screenutil`.
- Màu chủ đạo theo mùa (Spring/Summer/Autumn/Winter).

## Kiến trúc
Clean Architecture dạng đơn giản:
- `features/`
  - `calendar/` (domain, data, presentation)
  - `settings/` (domain, data, presentation)
- `core/`
  - `theme/`
  - `notifications/`
  - `utils/`
  - `widgets/`
- `di/` (providers)

Quản lý state bằng Riverpod (Notifier + Provider).

## Cấu trúc thư mục chính
- `lib/main.dart`  
  Khởi tạo app, load `SharedPreferences`, init notifications.
- `lib/src/app/calendar_app.dart`  
  App root, theme, localization, screen util.
- `lib/src/features/calendar/presentation/pages/calendar_page.dart`  
  UI lịch, month grid, chi tiết ngày, note/important.
- `lib/src/features/calendar/domain/services/vn_lunar_converter.dart`  
  Chuyển đổi lịch dương/âm.
- `lib/src/features/calendar/domain/services/holiday_service.dart`  
  Dữ liệu ngày lễ.
- `lib/src/core/notifications/notification_service.dart`  
  Local notifications.

## Chạy dự án
```bash
flutter pub get
flutter run
```

## Chạy test
```bash
flutter test
```

## CI/CD
Dự án đã được cấu hình GitHub Actions theo hướng production-ready:

- CI workflow: `.github/workflows/ci.yml`
  - Trigger khi push vào `main`, `develop`, `release/**` và khi mở Pull Request.
  - Chạy tuần tự: `flutter pub get` -> format check -> `flutter analyze` -> `flutter test --coverage`.
  - Upload artifact coverage (`coverage/lcov.info`).

- Android CD workflow: `.github/workflows/release-android.yml`
  - Trigger tự động khi push tag dạng `v*` (ví dụ: `v1.0.0`).
  - Có thể chạy tay bằng `workflow_dispatch` để build `apk`, `aab` hoặc cả hai.
  - Khi là tag release, workflow sẽ bắt buộc có signing secrets để tạo build ký release.

- Dependabot: `.github/dependabot.yml`
  - Tự động tạo PR cập nhật dependencies cho `pub` và GitHub Actions hàng tuần.

### Secrets cần cấu hình cho Android Release
Thiết lập trong GitHub Repository Settings -> Secrets and variables -> Actions:

- `ANDROID_KEYSTORE_BASE64`: file keystore đã encode base64
- `ANDROID_KEYSTORE_PASSWORD`
- `ANDROID_KEY_ALIAS`
- `ANDROID_KEY_PASSWORD`

Ví dụ encode keystore:

```bash
base64 -i android/app/upload-keystore.jks | pbcopy
```

### Cách phát hành bản Android

1. Tăng version trong `pubspec.yaml`.
2. Commit và push lên nhánh chính.
3. Tạo tag release:

```bash
git tag v1.0.0
git push origin v1.0.0
```

4. Workflow sẽ build APK/AAB và tạo GitHub Release tự động.

## Localization (VI/EN)
File `.arb`:
- `lib/l10n/app_vi.arb`
- `lib/l10n/app_en.arb`

Generate:
```bash
flutter gen-l10n
```

## Icon app
Đặt file icon tại:
- `assets/icons/app_icon.png`

Generate launcher icons:
```bash
flutter pub run flutter_launcher_icons
```

## Notifications
Thông báo local dùng `flutter_local_notifications`.

Android:
- Đã thêm permission `POST_NOTIFICATIONS` trong `AndroidManifest.xml`.

iOS:
- Có sẵn `NSPhotoLibraryUsageDescription` cho chọn hình nền.
- Hệ thống sẽ hỏi quyền notifications khi chạy app.

## Lưu ý kỹ thuật
- Lịch âm sử dụng thuật toán Ho Ngoc Duc, timezone mặc định: UTC+7.
- Thông báo tự schedule lúc 8:00 sáng trong ngày.

## Troubleshooting
- Nếu gặp lỗi Gradle `checkDebugAarMetadata`:
  - Đã bật core library desugaring trong `android/app/build.gradle.kts`.
- Nếu thiếu asset hoặc icon:
  - Kiểm tra `assets/icons/app_icon.png` và chạy lại lệnh generate icon.
