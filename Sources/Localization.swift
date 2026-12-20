import Foundation

enum AppLanguage: String, Codable, CaseIterable, Identifiable {
    case vi
    case en

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .vi: return "Tiếng Việt"
        case .en: return "English"
        }
    }

    var shortCode: String {
        switch self {
        case .vi: return "VI"
        case .en: return "EN"
        }
    }
}

/// Bộ từ điển song ngữ Tiếng Việt / English cho toàn bộ giao diện LyCute.
struct L10n {
    let lang: AppLanguage

    private func t(_ vi: String, _ en: String) -> String {
        lang == .vi ? vi : en
    }

    // Tabs & Navigation
    var home: String { t("Trang chủ", "Home") }
    var clips: String { t("Clip", "Clips") }
    var search: String { t("Tìm kiếm", "Search") }
    var myLyCute: String { t("LyCute của tôi", "My LyCute") }
    var adminPanel: String { t("Quản trị Admin", "Admin Panel") }

    // Home Filter Pills
    var filterAll: String { t("Tất cả", "All") }
    var filterSeries: String { t("Series", "Series") }
    var filterMovies: String { t("Phim", "Movies") }
    var filterNewHot: String { t("Mới & Hot", "New & Hot") }
    var filterCategories: String { t("Thể loại", "Categories") }
    var allCategories: String { t("Tất cả thể loại", "All Categories") }

    // Home Shelves & Hero
    var play: String { t("Phát", "Play") }
    var playSeries: String { t("Phát series", "Play Series") }
    var continueWatching: String { t("Tiếp tục xem", "Continue Watching") }
    var myList: String { t("Danh sách của tôi", "My List") }
    var addedToList: String { t("Đã thêm", "In My List") }
    var seeAll: String { t("Xem tất cả", "See All") }
    var recentlyAdded: String { t("Mới thêm", "Recently Added") }
    var onlyOnLyCute: String { t("Chỉ có trên LyCute", "Only on LyCute") }
    var newOnLyCute: String { t("Mới trên LyCute", "New on LyCute") }
    var mostRewatchedSeries: String { t("Series được xem lại nhiều nhất", "Most Rewatched Series") }
    var youMightLove: String { t("Có thể bạn sẽ mê các tác phẩm này", "We Think You'll Love These") }
    var topRatedPicks: String { t("Tác phẩm được đánh giá cao", "Critically Acclaimed Picks") }
    var trailersWatched: String { t("Trailer bạn đã xem", "Trailers You've Watched") }
    func continueWatchingFor(_ name: String) -> String {
        t("Danh sách Tiếp tục xem của \(name)", "Continue Watching for \(name)")
    }

    // Search
    var searchPlaceholder: String { t("Tìm kiếm series, phim...", "Search series, movies...") }
    var cancel: String { t("Hủy", "Cancel") }
    var recommendedTitles: String { t("Series và phim được đề xuất", "Recommended Series & Movies") }
    var searchResults: String { t("Kết quả tìm kiếm", "Search Results") }
    var noResults: String { t("Không tìm thấy phim phù hợp", "No matching titles found") }

    // Downloads & Notifications
    var downloads: String { t("Tải xuống", "Downloads") }
    var downloadsSubtitle: String {
        t("Các bộ phim và series bạn tải xuống xuất hiện tại đây.",
          "Movies and shows that you download appear here.")
    }
    var noDownloadsYet: String {
        t("Chưa có phim tải xuống nào. Nhấn nút Tải xuống trong trang phim để lưu xem nhanh.",
          "No downloads yet. Tap Download inside a title to save it here.")
    }
    var notifications: String { t("Thông báo", "Notifications") }
    var removeFromContinue: String { t("Xóa khỏi Tiếp tục xem", "Remove from Continue Watching") }
    var detailsAndMore: String { t("Thông tin & Tập phim", "Details & Episodes") }

    // Detail View
    var resumeWatch: String { t("Tiếp tục xem", "Resume") }
    var download: String { t("Tải xuống", "Download") }
    var downloaded: String { t("Đã tải xuống", "Downloaded") }
    var rate: String { t("Xếp hạng", "Rate") }
    var share: String { t("Chia sẻ", "Share") }
    var editMovie: String { t("Sửa phim", "Edit Title") }
    var castLabel: String { t("Diễn viên", "Cast") }
    var creatorLabel: String { t("Tác giả", "Creator") }
    var tabEpisodes: String { t("Các tập", "Episodes") }
    var tabCollection: String { t("Bộ sưu tập", "Collection") }
    var tabSimilar: String { t("Nội dung tương tự", "More Like This") }
    var tabTrailers: String { t("Trailer", "Trailers & More") }
    var watchTrailer: String { t("Xem Trailer", "Watch Trailer") }
    var youtubeTrailer: String { t("Trailer YouTube", "YouTube Trailer") }
    var noTrailerYet: String { t("Phim này chưa có trailer. Admin có thể thêm link YouTube trong phần Sửa phim.", "No trailer yet. Admin can add a YouTube link in Edit Title.") }
    func seasonLabel(_ n: Int) -> String { t("Phần \(n)", "Season \(n)") }
    func seasonsCount(_ n: Int) -> String { t("\(n) phần", n == 1 ? "1 Season" : "\(n) Seasons") }
    func episodesCount(_ n: Int) -> String { t("\(n) tập", n == 1 ? "1 Episode" : "\(n) Episodes") }
    func downloadSeason(_ n: Int) -> String { t("Tải xuống\nMùa \(n)", "Download\nSeason \(n)") }
    func timeLeftMinutes(_ mins: Int) -> String { t("còn \(mins)p", "\(mins)m left") }
    var ratingNotForMe: String { t("Không hợp gu", "Not for me") }
    var ratingLike: String { t("Tôi thích", "I like this") }
    var ratingLove: String { t("Rất mê!", "Love this!") }
    var noStreamSource: String { t("Chưa có nguồn phát", "No stream available") }
    var movieDeleted: String { t("Phim này đã bị xóa.", "This title was removed.") }

    // Player
    var saveClip: String { t("Lưu", "Clip") }
    var speed: String { t("Tốc độ", "Speed") }
    var episodes: String { t("Các tập", "Episodes") }
    var audioSubtitles: String { t("Âm thanh và phụ đề", "Audio & Subtitles") }
    var nextEpisode: String { t("Tập tiếp theo", "Next Episode") }
    var screenLocked: String { t("Đã khóa màn hình", "Screen Locked") }
    var tapToUnlock: String { t("Chạm để mở khóa", "Tap to Unlock") }
    var audioTrack: String { t("Âm thanh", "Audio") }
    var subtitleTrack: String { t("Phụ đề", "Subtitles") }
    var off: String { t("Tắt", "Off") }
    var originalDefault: String { t("Mặc định (Gốc)", "Default (Original)") }
    var close: String { t("Đóng", "Close") }

    // Profile & Settings
    var editProfile: String { t("Chỉnh sửa hồ sơ", "Edit Profile") }
    var profileName: String { t("Tên hồ sơ", "Profile Name") }
    var appIconTitle: String { t("Biểu tượng ứng dụng", "App Icon") }
    var appIconSubtitle: String { t("Chọn 1 trong 5 logo LyCute", "Choose from 5 LyCute icons") }
    var chooseAppIcon: String { t("Chọn logo ứng dụng", "Choose App Icon") }
    var appIconHint: String {
        t("Biểu tượng đã chọn sẽ áp dụng cho màn hình chính iPhone và thanh tiêu đề trong LyCute.",
          "The selected icon applies to your iPhone Home Screen and the LyCute header.")
    }
    var displayLanguage: String { t("Ngôn ngữ hiển thị", "Display Language") }
    var audioAndSubsSetting: String { t("Âm thanh và phụ đề", "Audio & Subtitles") }
    var profileLock: String { t("Khóa hồ sơ", "Profile Lock") }
    var profileLockSubtitleOff: String { t("Thêm mã PIN gồm 4 chữ số vào hồ sơ này", "Add a 4-digit PIN to this profile") }
    var profileLockSubtitleOn: String { t("Đang bật khóa mã PIN 4 số", "4-digit PIN lock enabled") }
    var parentalControls: String { t("Tính năng kiểm soát của cha mẹ", "Maturity Settings") }
    var unrestricted: String { t("Không giới hạn", "No Restrictions") }
    var autoplayNext: String { t("Tự động phát tập tiếp theo", "Autoplay Next Episode") }
    var autoplayPreviews: String { t("Tự động phát bản xem trước", "Autoplay Previews") }
    var changePassword: String { t("Đổi mật khẩu", "Change Password") }
    var signOut: String { t("Đăng xuất", "Sign Out") }
    var chooseAvatar: String { t("Chọn ảnh đại diện", "Choose Avatar") }

    // Auth
    var loginTab: String { t("Đăng nhập", "Sign In") }
    var registerTab: String { t("Đăng ký", "Sign Up") }
    var loginSubtitle: String { t("Đăng nhập để xem phim trên LyCute", "Sign in to watch on LyCute") }
    var registerSubtitle: String { t("Tạo tài khoản mới (cần Admin duyệt)", "Create an account (Admin approval required)") }
    var usernameLabel: String { t("Tên đăng nhập", "Username") }
    var usernamePlaceholder: String { t("Nhập username...", "Enter username...") }
    var passwordLabel: String { t("Mật khẩu", "Password") }
    var passwordPlaceholder: String { t("Nhập mật khẩu...", "Enter password...") }
    var registerNote: String {
        t("Chỉ cần nhập username và mật khẩu. Tài khoản sẽ ở trạng thái Chờ duyệt cho đến khi Admin phê duyệt.",
          "Only username and password are needed. Your account stays Pending until an Admin approves it.")
    }
    var submitRegister: String { t("Gửi yêu cầu tạo tài khoản", "Request Account") }
    var defaultAdminHint: String { t("Tài khoản Admin mặc định", "Default Admin Account") }
    var currentPassword: String { t("Mật khẩu hiện tại", "Current Password") }
    var newPassword: String { t("Mật khẩu mới (tối thiểu 4 ký tự)", "New Password (min 4 chars)") }
    var save: String { t("Lưu", "Save") }
    var done: String { t("Xong", "Done") }

    // Admin
    var manageMovies: String { t("Phim", "Titles") }
    var manageAccounts: String { t("Tài khoản", "Accounts") }
    var postNewMovie: String { t("Đăng phim mới (Phim dài hoặc Phim tập)", "Post New Title (Movie or Series)") }
    var createAdminBtn: String { t("Tạo thêm tài khoản Admin", "Create Another Admin Account") }
    var pendingApproval: String { t("Chờ Admin duyệt", "Pending Approval") }
    var approvedAccounts: String { t("Tài khoản đã duyệt", "Approved Accounts") }
    var rejectedAccounts: String { t("Đã từ chối", "Rejected") }
    var approve: String { t("Duyệt", "Approve") }
    var reject: String { t("Từ chối", "Reject") }
    var approveAgain: String { t("Duyệt lại", "Re-approve") }
    var delete: String { t("Xóa", "Delete") }
    var noPendingRequests: String { t("Không có yêu cầu đăng ký nào đang chờ duyệt.", "No pending signup requests.") }
    var filterMoviesPlaceholder: String { t("Lọc nhanh tên phim, thể loại...", "Quick filter title or genre...") }
    var confirmDeleteMovie: String { t("Xóa phim?", "Delete Title?") }
    var createAdminTitle: String { t("Tạo tài khoản Admin", "Create Admin Account") }
    var create: String { t("Tạo", "Create") }
    var promoteToAdmin: String { t("Cấp quyền Admin", "Promote to Admin") }
    var demoteToMember: String { t("Hạ về Thành viên", "Change to Member") }
    var deleteAccount: String { t("Xóa tài khoản", "Delete Account") }
    var singleMovieType: String { t("Phim dài (1 tập)", "Movie (1 Video)") }
    var seriesMovieType: String { t("Phim tập (nhiều tập)", "Series (Episodes)") }
    var singleBadge: String { t("PHIM DÀI", "MOVIE") }
    var seriesBadge: String { t("SERIES", "SERIES") }
    var addEpisode: String { t("Thêm tập mới", "Add Episode") }
    var editEpisode: String { t("Sửa tập", "Edit Episode") }
    var postTitle: String { t("Đăng phim mới", "Post New Title") }
    var editTitleHeader: String { t("Chỉnh sửa phim", "Edit Title") }
    var postBtn: String { t("Đăng", "Post") }
}
