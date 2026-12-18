# LyCute (SwiftUI, iOS 16+)

Ứng dụng xem phim iOS thiết kế theo phong cách Netflix hiện đại, hỗ trợ song ngữ **Tiếng Việt / English**, đổi **5 biểu tượng ứng dụng** ngay trong Cài đặt, hệ thống đăng ký tài khoản chờ Admin duyệt và quản trị phim dài / phim tập.

## Tính năng chính
- **Giao diện Netflix hiện đại:**
  - Thanh tab kính nổi (`FloatingGlassTabBar`): **Trang chủ**, **Clip**, **Tìm kiếm**, **LyCute của tôi**.
  - **Trang chủ:** Bộ lọc nhanh (`Tất cả`, `Series`, `Phim`, `Mới & Hot`, `Thể loại`), Hero Card bo góc phủ màu nền tự động, các hàng *Series được xem lại nhiều nhất*, *Có thể bạn sẽ mê*, *Tiếp tục xem* (card kèm nút `ⓘ` & `⋮`), *Chỉ có trên LyCute* (poster cao), *Mới thêm / Top 10*, *Mới trên LyCute* (banner 16:9).
  - **Trang Chi tiết:** Header xem trước 16:9, badge `Dolby VISION` / `HD`, nút *Tiếp tục xem* / *Tải xuống*, thanh tiến độ tập, 4 nút tương tác (*Danh sách*, *Xếp hạng*, *Chia sẻ*, *Tải mùa*), tab *Các tập* (chọn Phần/Mùa) · *Nội dung tương tự* · *Trailer*.
  - **Trình phát tùy biến:** Thanh trượt độ sáng màn hình dọc bên trái, tua ±10s, nút đánh giá nhanh, thanh tua đỏ, khóa màn hình, tốc độ phát (`0.5x–2x`), chọn tập ngay trong trình phát, chọn âm thanh & phụ đề thực tế từ luồng HLS, chuyển tập tiếp theo.
  - **Chỉnh sửa hồ sơ & Cài đặt:** Đổi tên hồ sơ & avatar, chọn **1 trong 5 logo LyCute** (đổi trực tiếp icon màn hình chính iPhone qua `setAlternateIconName`), chuyển đổi ngôn ngữ **Tiếng Việt / English**, khóa hồ sơ mã PIN 4 số, công tắc tự động phát, đổi mật khẩu.
- **Tài khoản & Quản trị Admin:**
  - Tạo tài khoản chỉ cần `username` + `mật khẩu`, cần Admin duyệt mới đăng nhập được.
  - Admin mặc định: tài khoản `admin` (mật khẩu lưu bằng mã băm SHA-256).
  - Admin có thể duyệt/từ chối tài khoản, tạo thêm tài khoản Admin, đăng/sửa/xóa phim dài (1 tập) và phim tập (thêm/sửa/xóa từng phần và từng tập).
