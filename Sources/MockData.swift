import Foundation

/// Dữ liệu mẫu dùng các video thử nghiệm / phim mã nguồn mở hợp pháp (Blender Foundation, Apple).
/// Thay bằng API backend của bạn khi có nguồn phim riêng.
enum MockData {
    static let movies: [Movie] = [
        Movie(id: 1, title: "Big Buck Bunny", year: 2008, rating: "P", genre: "Hoạt hình",
              duration: "10 phút",
              overview: "Chú thỏ khổng lồ hiền lành bị ba con thú nghịch ngợm trêu chọc và quyết định trả đũa.",
              streamURL: URL(string: "https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8")!,
              colorHexes: ["2E8B57", "0B3D2E"]),
        Movie(id: 2, title: "Sintel", year: 2010, rating: "T13", genre: "Hoạt hình",
              duration: "15 phút",
              overview: "Cô gái trẻ Sintel lên đường tìm lại chú rồng nhỏ mà cô đã nuôi và để mất.",
              streamURL: URL(string: "https://bitdash-a.akamaihd.net/content/sintel/hls/playlist.m3u8")!,
              colorHexes: ["C0392B", "2C1810"]),
        Movie(id: 3, title: "Tears of Steel", year: 2012, rating: "T13", genre: "Khoa học viễn tưởng",
              duration: "12 phút",
              overview: "Nhóm chiến binh và nhà khoa học tìm cách cứu thế giới khỏi cuộc nổi dậy của robot.",
              streamURL: URL(string: "https://demo.unified-streaming.com/k8s/features/stable/video/tears-of-steel/tears-of-steel.ism/.m3u8")!,
              colorHexes: ["1F6FEB", "0A1330"]),
        Movie(id: 4, title: "BipBop Advanced", year: 2016, rating: "P", genre: "Thử nghiệm",
              duration: "8 phút",
              overview: "Luồng HLS mẫu của Apple với nhiều chất lượng và phụ đề để kiểm tra trình phát.",
              streamURL: URL(string: "https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_fmp4/master.m3u8")!,
              colorHexes: ["8E44AD", "2B1138"]),
        Movie(id: 5, title: "BipBop 16:9", year: 2015, rating: "P", genre: "Thử nghiệm",
              duration: "6 phút",
              overview: "Luồng HLS mẫu tỷ lệ 16:9 của Apple.",
              streamURL: URL(string: "https://devstreaming-cdn.apple.com/videos/streaming/examples/bipbop_16x9/bipbop_16x9_variant.m3u8")!,
              colorHexes: ["F39C12", "3D2600"])
    ]
}
