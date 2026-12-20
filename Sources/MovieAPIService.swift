import Foundation

// MARK: - Online Search Result Model (TVMaze Series)

struct OnlineSeriesResult: Identifiable, Hashable {
    let id: Int
    let title: String
    let year: Int
    let genre: String
    let ratingText: String
    let overview: String
    let posterURL: String
    let backdropURL: String
}

enum MovieAPIError: LocalizedError {
    case invalidURL
    case badResponse
    case emptyResult

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Đường dẫn API không hợp lệ."
        case .badResponse: return "Không thể kết nối tới máy chủ API phim."
        case .emptyResult: return "Không tìm thấy phim nào từ nguồn API này."
        }
    }
}

// MARK: - Live Movie API Service (Apple Movies Vietnam + TVMaze Series + Custom JSON/M3U)

enum MovieAPIService {

    private static let fallbackPlayableStreams = [
        "https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8",
        "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/TearsOfSteel.mp4",
        "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/Sintel.mp4",
        "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4"
    ]

    private static let paletteCycle: [[String]] = [
        ["991B1B", "220808"],
        ["595B42", "1C1D16"],
        ["1D4ED8", "09132E"],
        ["7E22CE", "1F0933"],
        ["B45309", "2A1405"],
        ["047857", "05291E"]
    ]

    // MARK: 0. Phim Việt Nam Chính Chủ từ YouTube (15 phim có video YouTube chính thức khớp đúng từng phim)

    static func vietnameseOfficialYouTubeCatalog() -> [Movie] {
        return [
            Movie(
                title: "Bố Già (Bản Full YouTube)",
                tagline: "Full phim chính chủ • Trấn Thành Town",
                year: 2021, rating: "T13", genre: "Phim Việt",
                tags: ["Phim Việt", "YouTube Chính Chủ", "Gia đình"],
                duration: "Full YouTube", durationMinutes: 65,
                overview: "Bản phim gia đình đầy đủ phát hành chính thức trên kênh Trấn Thành Town, xoay quanh tình cha con và những góc khuất ấm áp trong con hẻm nhỏ Sài Gòn.",
                cast: "Trấn Thành, Tuấn Trần, Lê Giang, NSND Ngọc Giàu, Uyển Ân", creator: "Trấn Thành Town",
                type: .single, videoURLString: "",
                posterURLString: "https://upload.wikimedia.org/wikipedia/vi/7/72/Bo_gia_2021_ap_phich.jpg",
                backdropURLString: "https://upload.wikimedia.org/wikipedia/vi/7/72/Bo_gia_2021_ap_phich.jpg",
                trailerURLString: "https://www.youtube.com/watch?v=oA-BhGNK7qw",
                colorHexes: ["991B1B", "220808"], isTop10: true, isRecentlyAdded: true, isOnlyOnLyCute: true
            ),
            Movie(
                title: "Mai",
                tagline: "Trailer chính thức • Phim Trấn Thành",
                year: 2024, rating: "T18", genre: "Phim Việt",
                tags: ["Phim Việt", "YouTube Chính Chủ", "Tình cảm"],
                duration: "Trailer HD", durationMinutes: 3,
                overview: "Cuộc đời nhiều thăng trầm của Mai — một nữ nhân viên mát-xa gần 40 tuổi bất ngờ gặp Dương, chàng nhạc sĩ trẻ mang lại tia sáng mới giữa những định kiến khắt khe.",
                cast: "Phương Anh Đào, Tuấn Trần, Trấn Thành, Hồng Đào", creator: "Trấn Thành",
                type: .single, videoURLString: "",
                posterURLString: "https://upload.wikimedia.org/wikipedia/vi/3/36/Mai_2024_poster.jpg",
                backdropURLString: "https://upload.wikimedia.org/wikipedia/vi/3/36/Mai_2024_poster.jpg",
                trailerURLString: "https://www.youtube.com/watch?v=CUesOO2PA0k",
                colorHexes: ["991B1B", "220808"], isTop10: true, isRecentlyAdded: true, isOnlyOnLyCute: true
            ),
            Movie(
                title: "Địa Đạo: Mặt Trời Trong Bóng Tối",
                tagline: "Trailer chính thức • Galaxy Studio",
                year: 2025, rating: "T16", genre: "Phim Việt",
                tags: ["Phim Việt", "YouTube Chính Chủ", "Chiến tranh"],
                duration: "Trailer HD", durationMinutes: 3,
                overview: "Năm 1967, đội du kích 21 người do Bảy Theo chỉ huy bám trụ dưới địa đạo Củ Chi bảo vệ nhóm tình báo chiến lược giữa những trận càn ác liệt.",
                cast: "Thái Hòa, Quang Tuấn, Hồ Thu Anh, Diễm Hằng Lamoon", creator: "Bùi Thạc Chuyên",
                type: .single, videoURLString: "",
                posterURLString: "https://upload.wikimedia.org/wikipedia/vi/d/df/Diadao2024.jpg",
                backdropURLString: "https://upload.wikimedia.org/wikipedia/vi/d/df/Diadao2024.jpg",
                trailerURLString: "https://www.youtube.com/watch?v=xh6IDHjvytU",
                colorHexes: ["595B42", "1C1D16"], isTop10: true, isRecentlyAdded: true, isOnlyOnLyCute: true
            ),
            Movie(
                title: "Mưa Đỏ",
                tagline: "Trailer chính thức • Galaxy Studio",
                year: 2025, rating: "T16", genre: "Phim Việt",
                tags: ["Phim Việt", "YouTube Chính Chủ", "Lịch sử"],
                duration: "Trailer HD", durationMinutes: 3,
                overview: "Tái hiện 81 ngày đêm chiến đấu kiên cường của những người lính trẻ bảo vệ Thành cổ Quảng Trị mùa hè đỏ lửa 1972.",
                cast: "Đỗ Nhật Hoàng, Phương Nam, Lâm Thanh Nhã", creator: "Đặng Thái Huyền",
                type: .single, videoURLString: "",
                posterURLString: "https://upload.wikimedia.org/wikipedia/vi/4/49/Mua_do_poster.jpg",
                backdropURLString: "https://upload.wikimedia.org/wikipedia/vi/4/49/Mua_do_poster.jpg",
                trailerURLString: "https://www.youtube.com/watch?v=BD6PoZJdt_M",
                colorHexes: ["991B1B", "1F0808"], isTop10: true, isRecentlyAdded: true, isOnlyOnLyCute: true
            ),
            Movie(
                title: "Bộ Tứ Báo Thủ",
                tagline: "Trailer chính thức • Trấn Thành Town",
                year: 2025, rating: "T13", genre: "Phim Việt",
                tags: ["Phim Việt", "YouTube Chính Chủ", "Hài hước"],
                duration: "Trailer HD", durationMinutes: 3,
                overview: "Khi cuộc tình của Quốc Anh và Quỳnh Anh gặp sóng gió, bộ tứ người thân siêu lầy lội kéo nhau lên Đà Lạt giải cứu đầy dở khóc dở cười.",
                cast: "Trấn Thành, Lê Giang, Lê Dương Bảo Lâm, Uyển Ân, Tiểu Vy", creator: "Trấn Thành",
                type: .single, videoURLString: "",
                posterURLString: "https://upload.wikimedia.org/wikipedia/vi/2/24/Bo_tu_bao_thu_poster.jpg",
                backdropURLString: "https://upload.wikimedia.org/wikipedia/vi/2/24/Bo_tu_bao_thu_poster.jpg",
                trailerURLString: "https://www.youtube.com/watch?v=zKMOgOWn8lQ",
                colorHexes: ["B45309", "2A1405"], isTop10: true, isRecentlyAdded: true, isOnlyOnLyCute: false
            ),
            Movie(
                title: "Lật Mặt 7: Một Điều Ước",
                tagline: "Trailer chính thức • Ly Hai Production",
                year: 2024, rating: "K", genre: "Phim Việt",
                tags: ["Phim Việt", "YouTube Chính Chủ", "Gia đình"],
                duration: "Trailer HD", durationMinutes: 3,
                overview: "Bà Hai 73 tuổi sống một mình ở vùng quê thanh bình bỗng gặp tai nạn, buộc 5 người con trưởng thành phải thay phiên nhau chăm sóc mẹ.",
                cast: "Thanh Hiền, Trương Minh Cường, Đinh Y Nhung", creator: "Lý Hải",
                type: .single, videoURLString: "",
                posterURLString: "https://upload.wikimedia.org/wikipedia/vi/d/d4/%C3%81p_ph%C3%ADch_ch%C3%ADnh_th%E1%BB%A9c_L%E1%BA%ADt_m%E1%BA%B7t_7.jpg",
                backdropURLString: "https://upload.wikimedia.org/wikipedia/vi/d/d4/%C3%81p_ph%C3%ADch_ch%C3%ADnh_th%E1%BB%A9c_L%E1%BA%ADt_m%E1%BA%B7t_7.jpg",
                trailerURLString: "https://www.youtube.com/watch?v=d1ZHdosjNX8",
                colorHexes: ["047857", "05291E"], isTop10: true, isRecentlyAdded: true, isOnlyOnLyCute: true
            ),
            Movie(
                title: "Thám Tử Kiên: Kỳ Án Không Đầu",
                tagline: "Trailer chính thức • Phim Victor Vũ",
                year: 2025, rating: "T16", genre: "Phim Việt",
                tags: ["Phim Việt", "YouTube Chính Chủ", "Trinh thám"],
                duration: "Trailer HD", durationMinutes: 3,
                overview: "Thám tử Kiên lên miền ngược điều tra chuỗi vụ mất tích bí ẩn và lời đồn ma da rùng rợn đang gieo rắc kinh hoàng cho ngôi làng cổ.",
                cast: "Quốc Huy, Đinh Ngọc Diệp, Quốc Anh", creator: "Victor Vũ",
                type: .single, videoURLString: "",
                posterURLString: "https://upload.wikimedia.org/wikipedia/vi/4/49/Tham_tu_kien.jpg",
                backdropURLString: "https://upload.wikimedia.org/wikipedia/vi/4/49/Tham_tu_kien.jpg",
                trailerURLString: "https://www.youtube.com/watch?v=J0W4gWGJ7cc",
                colorHexes: ["1D4ED8", "09132E"], isTop10: false, isRecentlyAdded: true, isOnlyOnLyCute: true
            ),
            Movie(
                title: "Nhà Bà Nữ",
                tagline: "Trailer chính thức • Trấn Thành Town",
                year: 2023, rating: "T16", genre: "Phim Việt",
                tags: ["Phim Việt", "YouTube Chính Chủ", "Gia đình"],
                duration: "Trailer HD", durationMinutes: 3,
                overview: "Ba thế hệ phụ nữ sống chung dưới một mái nhà nơi sự kiểm soát quá mức của người mẹ đẩy con gái út vào cuộc nổi loạn thay đổi cả gia đình.",
                cast: "Lê Giang, Uyển Ân, Song Luân, Trấn Thành", creator: "Trấn Thành",
                type: .single, videoURLString: "",
                posterURLString: "https://upload.wikimedia.org/wikipedia/vi/6/6f/%C3%81p_ph%C3%ADch_phim_Nh%C3%A0_b%C3%A0_N%E1%BB%AF.jpg",
                backdropURLString: "https://upload.wikimedia.org/wikipedia/vi/6/6f/%C3%81p_ph%C3%ADch_phim_Nh%C3%A0_b%C3%A0_N%E1%BB%AF.jpg",
                trailerURLString: "https://www.youtube.com/watch?v=IkaP0KJWTsQ",
                colorHexes: ["B45309", "2A1405"], isTop10: false, isRecentlyAdded: false, isOnlyOnLyCute: false
            ),
            Movie(
                title: "Lật Mặt 6: Tấm Vé Định Mệnh",
                tagline: "Trailer chính thức • Netflix Vietnam",
                year: 2023, rating: "T16", genre: "Phim Việt",
                tags: ["Phim Việt", "YouTube Chính Chủ", "Giật gân"],
                duration: "Trailer HD", durationMinutes: 3,
                overview: "Nhóm 6 người bạn thân trúng độc đắc 136,8 tỷ nhưng người giữ vé lại qua đời, châm ngòi cho cuộc rượt đuổi đầy kịch tính.",
                cast: "Quốc Cường, Trung Dũng, Huy Khánh, Thanh Thức", creator: "Lý Hải",
                type: .single, videoURLString: "",
                posterURLString: "https://upload.wikimedia.org/wikipedia/vi/b/bc/L%E1%BA%ADt_m%E1%BA%B7t_6_poster.jpg",
                backdropURLString: "https://upload.wikimedia.org/wikipedia/vi/b/bc/L%E1%BA%ADt_m%E1%BA%B7t_6_poster.jpg",
                trailerURLString: "https://www.youtube.com/watch?v=L-XhraxUsAs",
                colorHexes: ["B45309", "2A1405"], isTop10: false, isRecentlyAdded: false, isOnlyOnLyCute: false
            ),
            Movie(
                title: "Tết Ở Làng Địa Ngục",
                tagline: "Trailer chính thức • K+ Original",
                year: 2023, rating: "T18", genre: "Phim Việt",
                tags: ["Phim Việt", "YouTube Chính Chủ", "Kinh dị"],
                duration: "Trailer HD", durationMinutes: 3,
                overview: "Ngôi làng hẻo lánh giữa rừng sâu nơi hậu duệ băng cướp năm xưa phải đối mặt với hàng loạt án mạng kỳ quái mỗi dịp giáp Tết.",
                cast: "Quang Tuấn, Nguyên Thảo, Võ Tấn Phát, Lan Phương", creator: "Trần Hữu Tấn",
                type: .single, videoURLString: "",
                posterURLString: "https://upload.wikimedia.org/wikipedia/vi/5/59/Poster_of_series_Hellbound_village_by_K%2B.jpg.png",
                backdropURLString: "https://upload.wikimedia.org/wikipedia/vi/5/59/Poster_of_series_Hellbound_village_by_K%2B.jpg.png",
                trailerURLString: "https://www.youtube.com/watch?v=C2V38ghWHlQ",
                colorHexes: ["7E22CE", "1F0933"], isTop10: false, isRecentlyAdded: true, isOnlyOnLyCute: true
            ),
            Movie(
                title: "Mắt Biếc",
                tagline: "Trailer chính thức • Galaxy Studio",
                year: 2019, rating: "T16", genre: "Phim Việt",
                tags: ["Phim Việt", "YouTube Chính Chủ", "Tình cảm"],
                duration: "Trailer HD", durationMinutes: 3,
                overview: "Chuyển thể từ tiểu thuyết Nguyễn Nhật Ánh, kể về mối tình đơn phương sâu sắc của Ngạn dành cho cô bạn thơ ấu Hà Lan mang đôi mắt biếc.",
                cast: "Trần Nghĩa, Trúc Anh, Trần Phong, Khánh Vân", creator: "Victor Vũ",
                type: .single, videoURLString: "",
                posterURLString: "https://upload.wikimedia.org/wikipedia/vi/4/42/%C3%81p_ph%C3%ADch_phim_M%E1%BA%AFt_bi%E1%BA%BFc.jpg",
                backdropURLString: "https://upload.wikimedia.org/wikipedia/vi/4/42/%C3%81p_ph%C3%ADch_phim_M%E1%BA%AFt_bi%E1%BA%BFc.jpg",
                trailerURLString: "https://www.youtube.com/watch?v=ITlQ0oU7tDA",
                colorHexes: ["1D4ED8", "09132E"], isTop10: false, isRecentlyAdded: false, isOnlyOnLyCute: false
            ),
            Movie(
                title: "Hai Phượng",
                tagline: "Trailer chính thức • CGV Cinemas Vietnam",
                year: 2019, rating: "T18", genre: "Phim Việt",
                tags: ["Phim Việt", "YouTube Chính Chủ", "Hành động"],
                duration: "Trailer HD", durationMinutes: 3,
                overview: "Cựu giang hồ Hai Phượng chỉ có 14 giờ đồng hồ một mình truy lùng băng nhóm bắt cóc khắp Sài Gòn để giành lại con gái nhỏ.",
                cast: "Ngô Thanh Vân, Cát Vi, Phan Thanh Nhiên", creator: "Lê Văn Kiệt",
                type: .single, videoURLString: "",
                posterURLString: "https://upload.wikimedia.org/wikipedia/vi/4/41/Hai_Phuong_-_Furie_poster.jpg",
                backdropURLString: "https://upload.wikimedia.org/wikipedia/vi/4/41/Hai_Phuong_-_Furie_poster.jpg",
                trailerURLString: "https://www.youtube.com/watch?v=THXPCF6UHh8",
                colorHexes: ["7E22CE", "1F0933"], isTop10: false, isRecentlyAdded: false, isOnlyOnLyCute: false
            ),
            Movie(
                title: "Đất Rừng Phương Nam",
                tagline: "Trailer chính thức • Trấn Thành Town",
                year: 2023, rating: "K", genre: "Phim Việt",
                tags: ["Phim Việt", "YouTube Chính Chủ", "Phiêu lưu"],
                duration: "Trailer HD", durationMinutes: 3,
                overview: "Cậu bé An xuôi dòng sông nước miền Tây tìm cha cùng sự cưu mang của những con người nghĩa hiệp Nam Bộ.",
                cast: "Hạo Khang, Tuấn Trần, Hồng Ánh, Trấn Thành", creator: "Nguyễn Quang Dũng",
                type: .single, videoURLString: "",
                posterURLString: "https://upload.wikimedia.org/wikipedia/vi/8/8c/%C4%90%E1%BA%A5t_r%E1%BB%ABng_ph%C6%B0%C6%A1ng_Nam_-_Official_poster.jpg",
                backdropURLString: "https://upload.wikimedia.org/wikipedia/vi/8/8c/%C4%90%E1%BA%A5t_r%E1%BB%ABng_ph%C6%B0%C6%A1ng_Nam_-_Official_poster.jpg",
                trailerURLString: "https://www.youtube.com/watch?v=hktzirCnJmQ",
                colorHexes: ["047857", "05291E"], isTop10: false, isRecentlyAdded: false, isOnlyOnLyCute: false
            ),
            Movie(
                title: "Tiệc Trăng Máu",
                tagline: "Trailer chính thức • Lotte Cinema Viet Nam",
                year: 2020, rating: "T18", genre: "Phim Việt",
                tags: ["Phim Việt", "YouTube Chính Chủ", "Chính kịch"],
                duration: "Trailer HD", durationMinutes: 3,
                overview: "Trong buổi họp mặt tân gia, nhóm bạn thân chơi trò công khai mọi tin nhắn và cuộc gọi đến điện thoại, khiến mọi bí mật lần lượt vỡ lở.",
                cast: "Thái Hòa, Hồng Ánh, Hứa Vĩ Văn, Thu Trang, Kaity Nguyễn", creator: "Nguyễn Quang Dũng",
                type: .single, videoURLString: "",
                posterURLString: "https://upload.wikimedia.org/wikipedia/vi/c/cc/Tiec_trang_mau_poster.jpg",
                backdropURLString: "https://upload.wikimedia.org/wikipedia/vi/c/cc/Tiec_trang_mau_poster.jpg",
                trailerURLString: "https://www.youtube.com/watch?v=uhE_1WXzQlU",
                colorHexes: ["991B1B", "1C0B10"], isTop10: false, isRecentlyAdded: false, isOnlyOnLyCute: false
            ),
            Movie(
                title: "Em Và Trịnh",
                tagline: "Trailer chính thức • Galaxy Studio",
                year: 2022, rating: "T13", genre: "Phim Việt",
                tags: ["Phim Việt", "YouTube Chính Chủ", "Âm nhạc"],
                duration: "Trailer HD", durationMinutes: 3,
                overview: "Tái hiện những năm tháng tuổi trẻ lãng mạn, những nàng thơ và giai điệu bất hủ của cố nhạc sĩ Trịnh Công Sơn.",
                cast: "Avin Lu, NSƯT Trần Lực, Hoàng Hà, Bùi Lan Hương", creator: "Phan Gia Nhật Linh",
                type: .single, videoURLString: "",
                posterURLString: "https://upload.wikimedia.org/wikipedia/vi/b/b3/Poster_gioi_thieu_phim_Em_va_Trinh.jpg",
                backdropURLString: "https://upload.wikimedia.org/wikipedia/vi/b/b3/Poster_gioi_thieu_phim_Em_va_Trinh.jpg",
                trailerURLString: "https://www.youtube.com/watch?v=IosqnBOkk2I",
                colorHexes: ["595B42", "1C1D16"], isTop10: false, isRecentlyAdded: false, isOnlyOnLyCute: false
            )
        ]
    }

    // MARK: 1. Apple Movies Multi-Genre API (10 thể loại chuẩn, 100% có poster HD & video .m4v khớp phim)

    struct AppleGenreFeed: Identifiable {
        let id: String
        let labelVi: String
        let labelEn: String
    }

    static let appleGenreFeeds: [AppleGenreFeed] = [
        AppleGenreFeed(id: "4401", labelVi: "Hành động", labelEn: "Action"),
        AppleGenreFeed(id: "4402", labelVi: "Anime", labelEn: "Anime"),
        AppleGenreFeed(id: "4408", labelVi: "Kinh dị", labelEn: "Horror"),
        AppleGenreFeed(id: "4416", labelVi: "Giật gân", labelEn: "Thriller"),
        AppleGenreFeed(id: "4413", labelVi: "Viễn tưởng", labelEn: "Sci-Fi"),
        AppleGenreFeed(id: "4412", labelVi: "Tình cảm", labelEn: "Romance"),
        AppleGenreFeed(id: "4404", labelVi: "Hài hước", labelEn: "Comedy"),
        AppleGenreFeed(id: "4406", labelVi: "Chính kịch", labelEn: "Drama"),
        AppleGenreFeed(id: "4410", labelVi: "Gia đình", labelEn: "Family"),
        AppleGenreFeed(id: "4405", labelVi: "Tài liệu", labelEn: "Documentary")
    ]

    static func fetchAppleMoviesAllGenres(country: String = "vn", perGenreLimit: Int = 12) async throws -> [Movie] {
        var collected: [Movie] = []
        var seenTitles = Set<String>()

        await withTaskGroup(of: (Int, [Movie]).self) { group in
            for (gIdx, feed) in appleGenreFeeds.enumerated() {
                group.addTask {
                    let list = (try? await fetchAppleTopMovies(country: country, limit: perGenreLimit, genreID: feed.id, overrideGenreLabel: feed.labelVi)) ?? []
                    return (gIdx, list)
                }
            }

            var buckets: [Int: [Movie]] = [:]
            for await (gIdx, list) in group {
                buckets[gIdx] = list
            }
            for gIdx in 0..<appleGenreFeeds.count {
                for m in (buckets[gIdx] ?? []) {
                    let key = m.title.lowercased()
                    if seenTitles.insert(key).inserted {
                        collected.append(m)
                    }
                }
            }
        }

        if collected.isEmpty {
            return try await fetchAppleTopMovies(country: country, limit: 40)
        }
        return collected
    }

    static func fetchAppleTopMovies(
        country: String = "vn",
        limit: Int = 60,
        genreID: String? = nil,
        overrideGenreLabel: String? = nil
    ) async throws -> [Movie] {
        let genrePart = genreID.map { "/genre=\($0)" } ?? ""
        guard let url = URL(string: "https://itunes.apple.com/\(country)/rss/topmovies/limit=\(limit)\(genrePart)/json") else {
            throw MovieAPIError.invalidURL
        }
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw MovieAPIError.badResponse
        }
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let feed = json["feed"] as? [String: Any],
              let entries = feed["entry"] as? [[String: Any]], !entries.isEmpty else {
            if country == "vn" {
                return try await fetchAppleTopMovies(country: "us", limit: limit)
            }
            throw MovieAPIError.emptyResult
        }

        var movies: [Movie] = []
        for (idx, entry) in entries.enumerated() {
            let nameDict = entry["im:name"] as? [String: Any]
            let title = (nameDict?["label"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            guard !title.isEmpty else { continue }

            let artistDict = entry["im:artist"] as? [String: Any]
            let creator = (artistDict?["label"] as? String) ?? "Apple Movies"

            let summaryDict = entry["summary"] as? [String: Any]
            let overview = (summaryDict?["label"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

            let catDict = entry["category"] as? [String: Any]
            let catAttrs = catDict?["attributes"] as? [String: Any]
            let rawGenre = (catAttrs?["label"] as? String) ?? "Action"
            let genre = overrideGenreLabel ?? translateGenre(rawGenre)

            let releaseDict = entry["im:releaseDate"] as? [String: Any]
            let releaseRaw = (releaseDict?["label"] as? String) ?? ""
            let year = Int(releaseRaw.prefix(4)) ?? Calendar.current.component(.year, from: Date())

            // Nâng độ phân giải poster Apple lên 600x900 chuẩn Retina
            var posterURL = ""
            if let images = entry["im:image"] as? [[String: Any]],
               let lastImg = images.last?["label"] as? String {
                posterURL = upgradeAppleArtwork(lastImg)
            }

            // Lấy link video .m4v phát trực tiếp từ Apple CDN
            var videoURL = ""
            if let links = entry["link"] as? [[String: Any]] {
                for link in links {
                    if let attrs = link["attributes"] as? [String: Any],
                       let mime = attrs["type"] as? String,
                       mime.lowercased().hasPrefix("video/"),
                       let href = attrs["href"] as? String {
                        videoURL = href
                        break
                    }
                }
            }
            // Chỉ giữ lại các phim có đủ cả poster thật và link video .m4v phát trực tiếp
            guard !videoURL.isEmpty, !posterURL.isEmpty else { continue }

            let movie = Movie(
                title: title,
                tagline: "Top #\(idx + 1) • Apple Movies \(country.uppercased())",
                year: year,
                rating: idx % 3 == 0 ? "T16" : "T13",
                genre: genre,
                tags: ["Phim dài", genre, "HD"],
                duration: "118p",
                durationMinutes: 118,
                overview: overview.isEmpty ? "Tác phẩm nổi bật trên bảng xếp hạng phim trực tuyến." : overview,
                cast: "",
                creator: creator,
                type: .single,
                videoURLString: videoURL,
                posterURLString: posterURL,
                backdropURLString: posterURL,
                colorHexes: paletteCycle[idx % paletteCycle.count],
                isTop10: idx < 10,
                isRecentlyAdded: idx < 6,
                isOnlyOnLyCute: idx % 2 == 0,
                hasDolbyVision: true
            )
            movies.append(movie)
        }

        if movies.isEmpty { throw MovieAPIError.emptyResult }
        return movies
    }

    // MARK: 2. TVMaze Public Series API (Tìm phim bộ + tải đầy đủ các Phần & Tập + Thumbnail 16:9)

    static func searchTVMazeSeries(query: String) async throws -> [OnlineSeriesResult] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let encoded = trimmed.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://api.tvmaze.com/search/shows?q=\(encoded)") else {
            throw MovieAPIError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw MovieAPIError.badResponse
        }
        guard let items = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] else {
            throw MovieAPIError.emptyResult
        }

        return items.compactMap { item -> OnlineSeriesResult? in
            guard let show = item["show"] as? [String: Any],
                  let id = show["id"] as? Int,
                  let name = show["name"] as? String else { return nil }
            let premiered = (show["premiered"] as? String) ?? ""
            let year = Int(premiered.prefix(4)) ?? 2024
            let genres = (show["genres"] as? [String]) ?? []
            let genre = translateGenre(genres.first ?? "Drama")
            let ratingDict = show["rating"] as? [String: Any]
            let avg = ratingDict?["average"] as? Double
            let ratingText = avg != nil ? String(format: "★ %.1f", avg!) : "T16"
            let rawSummary = (show["summary"] as? String) ?? ""
            let summary = stripHTML(rawSummary)
            let imgDict = show["image"] as? [String: Any]
            let original = (imgDict?["original"] as? String) ?? (imgDict?["medium"] as? String) ?? ""

            return OnlineSeriesResult(
                id: id,
                title: name,
                year: year,
                genre: genre,
                ratingText: ratingText,
                overview: summary.isEmpty ? "Series nổi bật từ TVMaze." : summary,
                posterURL: original,
                backdropURL: original
            )
        }
    }

    static func fetchTVMazeSeriesAsMovie(show: OnlineSeriesResult) async throws -> Movie {
        guard let epURL = URL(string: "https://api.tvmaze.com/shows/\(show.id)/episodes") else {
            throw MovieAPIError.invalidURL
        }
        let (data, response) = try await URLSession.shared.data(from: epURL)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw MovieAPIError.badResponse
        }

        var episodes: [Episode] = []
        if let rawEps = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] {
            for (idx, item) in rawEps.prefix(40).enumerated() {
                let season = (item["season"] as? Int) ?? 1
                let num = (item["number"] as? Int) ?? (idx + 1)
                let epTitle = (item["name"] as? String) ?? "Tập \(num)"
                let runtime = (item["runtime"] as? Int) ?? 48
                let rawDesc = (item["summary"] as? String) ?? ""
                let imgDict = item["image"] as? [String: Any]
                let thumb = (imgDict?["original"] as? String) ?? (imgDict?["medium"] as? String) ?? show.backdropURL

                episodes.append(Episode(
                    season: season,
                    number: num,
                    title: epTitle,
                    duration: "\(runtime)p",
                    durationMinutes: max(1, runtime),
                    overview: stripHTML(rawDesc),
                    videoURLString: fallbackPlayableStreams[idx % fallbackPlayableStreams.count],
                    thumbnailURLString: thumb
                ))
            }
        }

        if episodes.isEmpty {
            episodes = [
                Episode(
                    season: 1,
                    number: 1,
                    title: "Tập 1",
                    duration: "48p",
                    durationMinutes: 48,
                    overview: show.overview,
                    videoURLString: fallbackPlayableStreams[0],
                    thumbnailURLString: show.backdropURL
                )
            ]
        }

        let seasonCount = Set(episodes.map(\.season)).count
        return Movie(
            title: show.title,
            tagline: "\(show.ratingText) • \(seasonCount) phần",
            year: show.year,
            rating: "T16",
            genre: show.genre,
            tags: ["Series", show.genre, show.ratingText],
            duration: "\(episodes.count) tập",
            durationMinutes: episodes.first?.durationMinutes ?? 48,
            overview: show.overview,
            cast: "",
            creator: "TVMaze Series",
            type: .series,
            episodes: episodes,
            posterURLString: show.posterURL,
            backdropURLString: episodes.first?.thumbnailURLString.isEmpty == false ? episodes[0].thumbnailURLString : show.backdropURL,
            colorHexes: paletteCycle[abs(show.id) % paletteCycle.count],
            isTop10: true,
            isRecentlyAdded: true,
            isOnlyOnLyCute: true,
            hasDolbyVision: true
        )
    }

    // MARK: 3. Nhập phim từ Link API JSON hoặc danh sách .M3U tùy chỉnh

    static func importFromCustomURL(_ rawURL: String) async throws -> [Movie] {
        let trimmed = rawURL.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: trimmed),
              url.scheme == "http" || url.scheme == "https" else {
            throw MovieAPIError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw MovieAPIError.badResponse
        }

        // Trường hợp 1: Danh sách phát M3U (#EXTM3U)
        if let text = String(data: data, encoding: .utf8),
           text.contains("#EXTINF") {
            let parsed = parseM3UPlaylist(text)
            if !parsed.isEmpty { return parsed }
        }

        // Trường hợp 2: JSON API (hỗ trợ mảng trực tiếp hoặc bọc trong items/movies/data/results)
        let obj = try JSONSerialization.jsonObject(with: data)
        var rawItems: [[String: Any]] = []
        if let arr = obj as? [[String: Any]] {
            rawItems = arr
        } else if let dict = obj as? [String: Any] {
            for key in ["items", "movies", "data", "results"] {
                if let arr = dict[key] as? [[String: Any]] {
                    rawItems = arr
                    break
                }
            }
            if rawItems.isEmpty, let nested = dict["data"] as? [String: Any] {
                for key in ["items", "movies", "results"] {
                    if let arr = nested[key] as? [[String: Any]] {
                        rawItems = arr
                        break
                    }
                }
            }
            if rawItems.isEmpty, let single = dict["movie"] as? [String: Any] {
                rawItems = [single]
            } else if rawItems.isEmpty, (dict["title"] != nil || dict["name"] != nil) {
                rawItems = [dict]
            }
        }

        var movies: [Movie] = []
        for (idx, item) in rawItems.prefix(30).enumerated() {
            let title = (item["title"] as? String)
                ?? (item["name"] as? String)
                ?? (item["origin_name"] as? String)
                ?? ""
            let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !cleanTitle.isEmpty else { continue }

            let poster = (item["poster"] as? String)
                ?? (item["poster_url"] as? String)
                ?? (item["thumb_url"] as? String)
                ?? (item["image"] as? String)
                ?? ""
            let banner = (item["backdrop"] as? String)
                ?? (item["banner"] as? String)
                ?? (item["thumb_url"] as? String)
                ?? poster
            let stream = (item["video"] as? String)
                ?? (item["videoURL"] as? String)
                ?? (item["url"] as? String)
                ?? (item["stream"] as? String)
                ?? (item["link_m3u8"] as? String)
                ?? fallbackPlayableStreams[idx % fallbackPlayableStreams.count]
            let overview = stripHTML((item["overview"] as? String) ?? (item["content"] as? String) ?? (item["description"] as? String) ?? "")
            let year = (item["year"] as? Int) ?? Int((item["year"] as? String) ?? "") ?? 2026
            let genre = (item["genre"] as? String) ?? "Hành động"

            var eps: [Episode] = []
            if let rawEps = item["episodes"] as? [[String: Any]] {
                for (eIdx, eObj) in rawEps.enumerated() {
                    if let epLink = (eObj["url"] as? String) ?? (eObj["video"] as? String) ?? (eObj["link_m3u8"] as? String), !epLink.isEmpty {
                        eps.append(Episode(
                            season: (eObj["season"] as? Int) ?? 1,
                            number: (eObj["number"] as? Int) ?? (eIdx + 1),
                            title: (eObj["title"] as? String) ?? (eObj["name"] as? String) ?? "Tập \(eIdx + 1)",
                            duration: "45p",
                            durationMinutes: 45,
                            videoURLString: epLink,
                            thumbnailURLString: banner
                        ))
                    }
                }
            }

            let isSeries = !eps.isEmpty
            movies.append(Movie(
                title: cleanTitle,
                tagline: "Nhập từ API",
                year: year,
                rating: "T16",
                genre: genre,
                tags: [isSeries ? "Series" : "Phim dài", genre],
                duration: isSeries ? "\(eps.count) tập" : "95p",
                durationMinutes: 95,
                overview: overview.isEmpty ? "Phim được nhập tự động từ nguồn API." : overview,
                type: isSeries ? .series : .single,
                videoURLString: isSeries ? "" : stream,
                episodes: eps,
                posterURLString: poster,
                backdropURLString: banner,
                colorHexes: paletteCycle[idx % paletteCycle.count],
                isTop10: idx < 5,
                isRecentlyAdded: true,
                isOnlyOnLyCute: false,
                hasDolbyVision: true
            ))
        }

        if movies.isEmpty { throw MovieAPIError.emptyResult }
        return movies
    }

    // MARK: - Helpers

    private static func parseM3UPlaylist(_ text: String) -> [Movie] {
        let lines = text.components(separatedBy: .newlines).map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        var result: [Movie] = []
        var pendingTitle = ""
        var pendingLogo = ""
        var pendingGroup = "Tổng hợp"

        for line in lines {
            if line.hasPrefix("#EXTINF") {
                if let commaIdx = line.lastIndex(of: ",") {
                    pendingTitle = String(line[line.index(after: commaIdx)...]).trimmingCharacters(in: .whitespaces)
                }
                pendingLogo = extractAttribute(from: line, key: "tvg-logo") ?? ""
                pendingGroup = extractAttribute(from: line, key: "group-title") ?? "Tổng hợp"
            } else if !line.isEmpty && !line.hasPrefix("#"),
                      (line.hasPrefix("http://") || line.hasPrefix("https://")) {
                let idx = result.count
                let title = pendingTitle.isEmpty ? "Kênh / Phim #\(idx + 1)" : pendingTitle
                result.append(Movie(
                    title: title,
                    tagline: "M3U Stream",
                    year: 2026,
                    rating: "T13",
                    genre: pendingGroup,
                    tags: ["Phim dài", pendingGroup],
                    duration: "90p",
                    durationMinutes: 90,
                    overview: "Nhập tự động từ danh sách phát M3U.",
                    type: .single,
                    videoURLString: line,
                    posterURLString: pendingLogo,
                    backdropURLString: pendingLogo,
                    colorHexes: paletteCycle[idx % paletteCycle.count],
                    isTop10: idx < 5,
                    isRecentlyAdded: true
                ))
                pendingTitle = ""
                pendingLogo = ""
                if result.count >= 40 { break }
            }
        }
        return result
    }

    private static func extractAttribute(from line: String, key: String) -> String? {
        guard let range = line.range(of: "\(key)=\"") else { return nil }
        let rest = line[range.upperBound...]
        guard let end = rest.firstIndex(of: "\"") else { return nil }
        return String(rest[..<end])
    }

    private static func upgradeAppleArtwork(_ raw: String) -> String {
        if let regex = try? NSRegularExpression(pattern: "/\\d+x\\d+bb\\.(png|jpg)$", options: .caseInsensitive) {
            let range = NSRange(raw.startIndex..., in: raw)
            return regex.stringByReplacingMatches(in: raw, options: [], range: range, withTemplate: "/600x900bb.jpg")
        }
        return raw
    }

    private static func stripHTML(_ html: String) -> String {
        html.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#39;", with: "'")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func translateGenre(_ raw: String) -> String {
        let lower = raw.lowercased()
        if lower.contains("action") || lower.contains("adventure") { return "Hành động" }
        if lower.contains("sci-fi") || lower.contains("science") { return "Viễn tưởng" }
        if lower.contains("comedy") { return "Hài" }
        if lower.contains("horror") || lower.contains("thriller") { return "Giật gân" }
        if lower.contains("crime") || lower.contains("mystery") { return "Tội phạm" }
        if lower.contains("romance") { return "Tình cảm" }
        if lower.contains("animation") || lower.contains("kids") || lower.contains("family") { return "Hoạt hình" }
        if lower.contains("drama") { return "Kịch tính" }
        return raw
    }
}
