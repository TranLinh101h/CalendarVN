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
