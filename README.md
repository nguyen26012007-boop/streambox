# StreamBox (SwiftUI, iOS 16+)

App xem phim kiểu Netflix có quản trị tài khoản và kho phim:
- **Đăng ký & Đăng nhập:** Tạo tài khoản chỉ cần `username` và `mật khẩu`; tài khoản mới ở trạng thái **Chờ duyệt** và chỉ đăng nhập được sau khi **Admin duyệt**.
- **Tài khoản Admin mặc định:** `admin` / `admin123` (có thể đổi mật khẩu và tạo thêm tài khoản Admin khác trong tab **Quản trị**).
- **Quản trị tài khoản:** Duyệt / từ chối người đăng ký mới, tạo thêm tài khoản Admin, nâng/hạ quyền hoặc xóa tài khoản.
- **Quản trị phim:** Đăng phim mới, sửa phim, xóa phim, thêm/chỉnh sửa nội dung phim:
  - **Phim dài (1 tập):** đăng 1 nguồn video duy nhất (`.m3u8` / `.mp4`).
  - **Phim tập (nhiều tập):** thêm, sửa, xóa từng tập (số tập, tên tập, thời lượng, mô tả, link video).
- **Xem phim:** Trang chủ, Chi tiết, Danh sách tập, Trình phát HLS/MP4 (`AVKit` + chuyển tập tiếp theo), Tìm kiếm lọc Phim dài/Phim tập, Danh sách của tôi và Tiếp tục xem theo từng tài khoản.

## Build file `.ipa` tự động (GitHub Actions)
Mỗi lần push lên nhánh `main`, workflow `.github/workflows/build-ipa.yml` sẽ tự build và xuất artifact `StreamBox-ipa` (chứa `StreamBox.ipa`).
