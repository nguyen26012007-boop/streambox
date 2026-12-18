# StreamBox (SwiftUI, iOS 16+)

App xem phim kiểu Netflix: Trang chủ, Chi tiết, Trình phát HLS (AVKit, PiP), Tìm kiếm, Danh sách của tôi, Tiếp tục xem.

## Build file .ipa (không cần Mac)
1. Đẩy thư mục này lên GitHub (nhánh `main`).
2. Vào tab **Actions** → **Build IPA** → **Run workflow**.
3. Khi xong, tải artifact **StreamBox-ipa** (chứa `StreamBox.ipa`, chưa ký).
4. Dùng Sideloadly hoặc AltStore trên Windows, đăng nhập Apple ID để ký và cài lên iPhone.
   (Apple ID miễn phí: app hết hạn sau 7 ngày.)

## Nguồn phim
`Sources/MockData.swift` dùng các video thử nghiệm/mã nguồn mở hợp pháp. Thay bằng API backend của bạn
(chỉ dùng nội dung có bản quyền hợp lệ).
