import Foundation

struct SampleStream: Identifiable {
    let id = UUID()
    let name: String
    let url: String
}

/// Dữ liệu mẫu ban đầu (video mã nguồn mở / thử nghiệm hợp pháp từ Blender Foundation và Apple).
/// Admin có thể đăng mới, sửa, xóa phim và thêm/sửa từng tập trực tiếp ngay trong app.
enum MockData {
    static let sampleStreamURLs: [SampleStream] = [
        SampleStream(name: "Big Buck Bunny (HLS)", url: "https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8"),
        SampleStream(name: "Sintel (HLS)", url: "https://bitdash-a.akamaihd.net/content/sintel/hls/playlist.m3u8"),
        SampleStream(name: "Tears of Steel (HLS)", url: "https://demo.unified-streaming.com/k8s/features/stable/video/tears-of-steel/tears-of-steel.ism/.m3u8"),
        SampleStream(name: "Apple BipBop HD (HLS)", url: "https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_fmp4/master.m3u8"),
        SampleStream(name: "Apple BipBop 16:9 (HLS)", url: "https://devstreaming-cdn.apple.com/videos/streaming/examples/bipbop_16x9/bipbop_16x9_variant.m3u8")
    ]

    static let movies: [Movie] = [
        Movie(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111101")!,
            title: "Big Buck Bunny",
            year: 2008,
            rating: "P",
            genre: "Hoạt hình",
            duration: "10 phút",
            overview: "Chú thỏ khổng lồ hiền lành bị ba con thú nghịch ngợm trêu chọc và quyết định lên kế hoạch trả đũa đầy hài hước.",
            type: .single,
            videoURLString: "https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8",
            colorHexes: ["2E8B57", "0B3D2E"]
        ),
        Movie(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111102")!,
            title: "Sintel",
            year: 2010,
            rating: "T13",
            genre: "Hoạt hình",
            duration: "15 phút",
            overview: "Cô gái trẻ Sintel băng qua nhiều vùng đất nguy hiểm để tìm lại chú rồng nhỏ mà cô từng cứu giúp và nuôi lớn.",
            type: .single,
            videoURLString: "https://bitdash-a.akamaihd.net/content/sintel/hls/playlist.m3u8",
            colorHexes: ["C0392B", "2C1810"]
        ),
        Movie(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111103")!,
            title: "Tears of Steel",
            year: 2012,
            rating: "T13",
            genre: "Khoa học viễn tưởng",
            duration: "12 phút",
            overview: "Nhóm chiến binh và nhà khoa học ở Amsterdam tìm cách cứu thế giới trước cuộc nổi dậy của đội quân robot.",
            type: .single,
            videoURLString: "https://demo.unified-streaming.com/k8s/features/stable/video/tears-of-steel/tears-of-steel.ism/.m3u8",
            colorHexes: ["1F6FEB", "0A1330"]
        ),
        Movie(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111104")!,
            title: "Biên Niên Sử StreamBox",
            year: 2026,
            rating: "T13",
            genre: "Hành động",
            duration: "3 tập",
            overview: "Series mẫu dạng phim bộ nhiều tập để bạn trải nghiệm phát từng tập và dùng tài khoản Admin thêm/sửa tập mới.",
            type: .series,
            episodes: [
                Episode(
                    id: UUID(uuidString: "22222222-2222-2222-2222-222222222201")!,
                    number: 1,
                    title: "Khởi đầu hành trình",
                    duration: "8 phút",
                    overview: "Tập mở màn giới thiệu các nhân vật chính và nhiệm vụ đầu tiên.",
                    videoURLString: "https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_fmp4/master.m3u8"
                ),
                Episode(
                    id: UUID(uuidString: "22222222-2222-2222-2222-222222222202")!,
                    number: 2,
                    title: "Bí mật tín hiệu",
                    duration: "6 phút",
                    overview: "Nhóm điều tra lần theo tín hiệu phát sóng bí ẩn xuyên màn đêm.",
                    videoURLString: "https://devstreaming-cdn.apple.com/videos/streaming/examples/bipbop_16x9/bipbop_16x9_variant.m3u8"
                ),
                Episode(
                    id: UUID(uuidString: "22222222-2222-2222-2222-222222222203")!,
                    number: 3,
                    title: "Đoạn kết bất ngờ",
                    duration: "10 phút",
                    overview: "Cao trào của mùa 1 khi mọi manh mối dần lộ diện.",
                    videoURLString: "https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8"
                )
            ],
            colorHexes: ["8E44AD", "2B1138"]
        )
    ]
}
