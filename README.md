# calendar_vn

Lịch Việt là một ứng dụng lịch đa năng được xây dựng bằng Flutter, dành riêng cho người dùng Việt Nam. Ứng dụng cung cấp giao diện lịch hiện đại với các tính năng đặc trưng của lịch Việt Nam.

## Tính năng chính

- **Lịch Dương và Âm**: Hiển thị cả lịch Dương lịch và lịch Âm lịch Việt Nam
- **Ngày lễ và Sự kiện**: Đánh dấu các ngày lễ, tết truyền thống Việt Nam
- **Giao diện tùy chỉnh**: Hỗ trợ chế độ sáng/tối và hình nền tùy chỉnh
- **Đa ngôn ngữ**: Hỗ trợ tiếng Việt và tiếng Anh
- **Thiết kế theo mùa**: Giao diện thay đổi theo mùa trong năm

## Công nghệ sử dụng

- **Flutter**: Framework phát triển ứng dụng đa nền tảng
- **Riverpod**: Quản lý trạng thái ứng dụng
- **Shared Preferences**: Lưu trữ cài đặt cục bộ
- **Image Picker**: Chọn hình ảnh làm nền
- **Intl**: Hỗ trợ đa ngôn ngữ và định dạng ngày tháng

## Cài đặt và chạy

1. Đảm bảo đã cài đặt Flutter SDK
2. Clone repository này
3. Chạy lệnh sau để cài đặt dependencies:

```bash
flutter pub get
```

4. Chạy ứng dụng:

```bash
flutter run
```

## Cấu trúc dự án

```
lib/
├── l10n/           # Tập tin đa ngôn ngữ
├── src/
│   ├── app/        # Cấu hình ứng dụng chính
│   ├── core/       # Các thành phần cốt lõi (theme, utils)
│   ├── di/         # Dependency injection
│   └── features/   # Các tính năng chính
│       ├── calendar/    # Tính năng lịch
│       └── settings/    # Cài đặt ứng dụng
```

## Đóng góp

Mọi đóng góp đều được chào đón! Vui lòng tạo issue hoặc pull request.

## Giấy phép

Dự án này sử dụng giấy phép MIT.
