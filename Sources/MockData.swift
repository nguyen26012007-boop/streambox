import Foundation

struct SampleStream: Identifiable {
    let id = UUID()
    let name: String
    let url: String
}

/// Kho dữ liệu mẫu giàu nội dung để giao diện LyCute hiển thị đầy đủ các mục giống mẫu Netflix.
/// Toàn bộ link phát là video HLS mã nguồn mở / thử nghiệm hợp pháp; Admin có thể đăng/sửa/xóa ngay trong app.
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
            title: "Đặc Nhiệm: Sư Tử Cái",
            tagline: "Nhiệm vụ tối mật đằng sau phòng tuyến",
            year: 2025,
            rating: "T18",
            genre: "Kịch tính",
            tags: ["Series", "Kịch tính", "Giật gân", "Điệp viên"],
            duration: "2 phần",
            durationMinutes: 48,
            overview: "Nữ chỉ huy Joe cân bằng giữa cuộc sống cá nhân và chương trình điệp viên ngầm nguy hiểm nhất thế giới khi tuyển mộ những đặc vụ mới xâm nhập vào mạng lưới tội phạm quốc tế.",
            cast: "Zoe Saldaña, Nicole Kidman, Morgan Freeman, Laysla De Oliveira",
            creator: "Taylor Sheridan",
            type: .series,
            episodes: [
                Episode(
                    id: UUID(uuidString: "22222222-2222-2222-2222-222222222101")!,
                    season: 1,
                    number: 1,
                    title: "Lần đầu ra trận",
                    duration: "51p",
                    durationMinutes: 51,
                    overview: "Sau một nhiệm vụ thất bại ở nước ngoài, Joe tìm kiếm một gương mặt mới gan dạ để bước vào chiến dịch mật.",
                    videoURLString: "https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_fmp4/master.m3u8"
                ),
                Episode(
                    id: UUID(uuidString: "22222222-2222-2222-2222-222222222102")!,
                    season: 1,
                    number: 2,
                    title: "Thử thách sinh tử",
                    duration: "44p",
                    durationMinutes: 44,
                    overview: "Quá trình huấn luyện khắc nghiệt đẩy giới hạn thể chất và tinh thần của cả đội lên đỉnh điểm.",
                    videoURLString: "https://devstreaming-cdn.apple.com/videos/streaming/examples/bipbop_16x9/bipbop_16x9_variant.m3u8"
                ),
                Episode(
                    id: UUID(uuidString: "22222222-2222-2222-2222-222222222103")!,
                    season: 2,
                    number: 1,
                    title: "Bão sa mạc",
                    duration: "49p",
                    durationMinutes: 49,
                    overview: "Chiến dịch mới buộc toàn đội quay lại điểm nóng biên giới với kế hoạch táo bạo hơn bao giờ hết.",
                    videoURLString: "https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8"
                )
            ],
            colorHexes: ["67654B", "1B1B14"],
            isTop10: true,
            isRecentlyAdded: true,
            isOnlyOnLyCute: true,
            hasDolbyVision: true
        ),
        Movie(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111102")!,
            title: "Phi Vụ Triệu Đô",
            tagline: "Thế giới của Phi vụ triệu đô sẽ tiếp diễn",
            year: 2021,
            rating: "T18",
            genre: "Tội phạm",
            tags: ["Series", "Tội phạm", "Giật gân", "Hành động"],
            duration: "3 phần",
            durationMinutes: 49,
            overview: "Ngay khi thanh tra Sierra dàn dựng kế hoạch nhằm lén đưa một đội vào Ngân hàng Tây Ban Nha, Giáo sư và Raquel mất liên lạc với Palermo.",
            cast: "Úrsula Corberó, Álvaro Morte, Itziar Ituño, Pedro Alonso",
            creator: "Álex Pina",
            type: .series,
            episodes: [
                Episode(
                    id: UUID(uuidString: "22222222-2222-2222-2222-222222222201")!,
                    season: 1,
                    number: 1,
                    title: "Chúng tôi đã trở lại",
                    duration: "51p",
                    durationMinutes: 51,
                    overview: "Khi Río bị bắt, Tokyo tuyệt vọng tìm đến Giáo sư để nhờ giúp đỡ. Cả nhóm tái hợp để tìm cách cứu Río với kế hoạch táo bạo hơn bao giờ hết.",
                    videoURLString: "https://bitdash-a.akamaihd.net/content/sintel/hls/playlist.m3u8"
                ),
                Episode(
                    id: UUID(uuidString: "22222222-2222-2222-2222-222222222202")!,
                    season: 1,
                    number: 2,
                    title: "Aikido",
                    duration: "42p",
                    durationMinutes: 42,
                    overview: "Giáo sư nhờ đến Martín để thực hiện kế hoạch của anh trai ông ta và nhắm vào Ngân hàng Tây Ban Nha. Bước đầu tiên là gì? Gây náo loạn.",
                    videoURLString: "https://demo.unified-streaming.com/k8s/features/stable/video/tears-of-steel/tears-of-steel.ism/.m3u8"
                ),
                Episode(
                    id: UUID(uuidString: "22222222-2222-2222-2222-222222222203")!,
                    season: 1,
                    number: 3,
                    title: "48 m dưới lòng đất",
                    duration: "49p",
                    durationMinutes: 49,
                    overview: "Nỗ lực của Tokyo và Nairobi thất bại thảm hại. Giáo sư nhớ lại những gì Berlín đã nói về cách họ có thể trộm vàng từ hầm vàng ngập nước.",
                    videoURLString: "https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8"
                ),
                Episode(
                    id: UUID(uuidString: "22222222-2222-2222-2222-222222222204")!,
                    season: 2,
                    number: 1,
                    title: "Mọi thứ đều lu mờ",
                    duration: "46p",
                    durationMinutes: 46,
                    overview: "Mọi kế hoạch đứng trước nguy cơ đổ vỡ khi lực lượng đặc nhiệm tiến sát trung tâm chỉ huy.",
                    videoURLString: "https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_fmp4/master.m3u8"
                )
            ],
            colorHexes: ["B91C1C", "230808"],
            isTop10: true,
            isRecentlyAdded: false,
            isOnlyOnLyCute: true,
            hasDolbyVision: true
        ),
        Movie(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111103")!,
            title: "Tears of Steel",
            tagline: "Cuộc chiến bảo vệ tương lai nhân loại",
            year: 2024,
            rating: "T13",
            genre: "Khoa học viễn tưởng",
            tags: ["Phim dài", "Viễn tưởng", "Hành động"],
            duration: "12p",
            durationMinutes: 12,
            overview: "Nhóm chiến binh và nhà khoa học tại Amsterdam tìm cách tái tạo ký ức quan trọng để cứu thế giới trước cuộc nổi dậy của robot.",
            cast: "Derek de Lint, Sergio Hasselbaink, Rogier Schippers",
            creator: "Ian Hubert",
            type: .single,
            videoURLString: "https://demo.unified-streaming.com/k8s/features/stable/video/tears-of-steel/tears-of-steel.ism/.m3u8",
            colorHexes: ["1D4ED8", "09132E"],
            isTop10: true,
            isRecentlyAdded: true,
            isOnlyOnLyCute: false,
            hasDolbyVision: true
        ),
        Movie(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111104")!,
            title: "Đế Chế Bóng Đêm",
            tagline: "Quyền lực luôn có cái giá của nó",
            year: 2026,
            rating: "T16",
            genre: "Chính kịch",
            tags: ["Series", "Chính kịch", "Gia tộc", "Bí ẩn"],
            duration: "2 tập",
            durationMinutes: 45,
            overview: "Cuộc tranh giành quyền lực âm thầm bên trong một đế chế tài chính lừng lẫy nơi mọi bí mật đều có thể phá hủy cả gia tộc.",
            cast: "Lâm Phong, Minh Hằng, Quốc Trường",
            creator: "LyCute Originals",
            type: .series,
            episodes: [
                Episode(
                    id: UUID(uuidString: "22222222-2222-2222-2222-222222222401")!,
                    season: 1,
                    number: 1,
                    title: "Người thừa kế ẩn danh",
                    duration: "48p",
                    durationMinutes: 48,
                    overview: "Bản di chúc bất ngờ thay đổi vị thế của tất cả thành viên trong hội đồng quản trị.",
                    videoURLString: "https://devstreaming-cdn.apple.com/videos/streaming/examples/bipbop_16x9/bipbop_16x9_variant.m3u8"
                ),
                Episode(
                    id: UUID(uuidString: "22222222-2222-2222-2222-222222222402")!,
                    season: 1,
                    number: 2,
                    title: "Bữa tiệc cuối tuần",
                    duration: "44p",
                    durationMinutes: 44,
                    overview: "Liên minh bí mật bị vạch trần ngay giữa đêm dạ tiệc thượng lưu.",
                    videoURLString: "https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8"
                )
            ],
            colorHexes: ["475569", "0F172A"],
            isTop10: false,
            isRecentlyAdded: true,
            isOnlyOnLyCute: true,
            hasDolbyVision: true
        ),
        Movie(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111105")!,
            title: "Sintel: Huyền Thoại Rồng",
            tagline: "Hành trình vượt bão tuyết tìm lại người bạn nhỏ",
            year: 2023,
            rating: "T13",
            genre: "Hoạt hình",
            tags: ["Phim dài", "Hoạt hình", "Phiêu lưu"],
            duration: "15p",
            durationMinutes: 15,
            overview: "Cô gái trẻ Sintel băng qua nhiều vùng đất nguy hiểm để tìm lại chú rồng nhỏ mà cô từng cứu giúp và nuôi lớn.",
            cast: "Halina Reijn, Thom Hoffman",
            creator: "Colin Levy",
            type: .single,
            videoURLString: "https://bitdash-a.akamaihd.net/content/sintel/hls/playlist.m3u8",
            colorHexes: ["C2410C", "291005"],
            isTop10: false,
            isRecentlyAdded: false,
            isOnlyOnLyCute: true,
            hasDolbyVision: false
        ),
        Movie(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111106")!,
            title: "Big Buck Bunny",
            tagline: "Kỳ nghỉ yên bình bỗng hóa đại chiến hài hước",
            year: 2022,
            rating: "P",
            genre: "Hoạt hình",
            tags: ["Phim dài", "Hoạt hình", "Hài hước", "Gia đình"],
            duration: "10p",
            durationMinutes: 10,
            overview: "Chú thỏ khổng lồ hiền lành bị ba con thú nghịch ngợm trêu chọc và quyết định lên kế hoạch trả đũa cực kỳ thông minh.",
            cast: "Blender Animation Studio",
            creator: "Sacha Goedegebure",
            type: .single,
            videoURLString: "https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8",
            colorHexes: ["047857", "05291E"],
            isTop10: true,
            isRecentlyAdded: true,
            isOnlyOnLyCute: false,
            hasDolbyVision: true
        ),
        Movie(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111107")!,
            title: "Tantara: Khúc Hát Mùa Xuân",
            tagline: "Mới trên LyCute • Tình yêu giữa ánh đèn sân khấu",
            year: 2026,
            rating: "T13",
            genre: "Tình cảm",
            tags: ["Phim dài", "Tình cảm", "Âm nhạc", "Chính kịch"],
            duration: "108p",
            durationMinutes: 108,
            overview: "Giữa bối cảnh ngành âm nhạc đang chuyển mình rực rỡ, hai tâm hồn trẻ khao khát tỏa sáng tìm thấy nhau qua những giai điệu khó quên.",
            cast: "Song Hye-kyo, Gong Yoo",
            creator: "Noh Hee-kyung",
            type: .single,
            videoURLString: "https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_fmp4/master.m3u8",
            colorHexes: ["B45309", "2A1405"],
            isTop10: true,
            isRecentlyAdded: true,
            isOnlyOnLyCute: true,
            hasDolbyVision: true
        )
    ]
}
