import SwiftUI
import PhotosUI
import UniformTypeIdentifiers
import UIKit

// MARK: - Khối chọn nguồn Video gọn sạch (chuyển nhanh Dán Link | Từ Máy)

struct VideoUploadSectionView: View {
    enum SourceMode: Int {
        case link
        case device
    }

    @EnvironmentObject var store: Store
    @Binding var localVideoFilename: String
    @Binding var videoURLString: String
    let onDetectedDurationMinutes: (Int) -> Void

    @State private var sourceMode: SourceMode = .link
    @State private var showFileImporter = false
    @State private var pickedVideoItem: PhotosPickerItem?
    @State private var isImportingVideo = false
    @State private var importError: String?

    private var detectedFormatBadge: String? {
        let lower = videoURLString.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !lower.isEmpty, URL(string: lower) != nil else { return nil }
        if lower.contains(".m3u8") { return "HLS (.m3u8)" }
        if lower.contains(".mp4") { return "MP4" }
        if lower.contains(".mov") { return "MOV" }
        if lower.hasPrefix("http://") || lower.hasPrefix("https://") { return "URL" }
        return nil
    }

    var body: some View {
        let isVi = store.language == .vi

        VStack(alignment: .leading, spacing: 12) {
            // Chuyển nhanh chế độ: Dán Link vs Từ Máy
            HStack(spacing: 6) {
                sourceTabButton(
                    icon: "link",
                    title: isVi ? "Dán link video" : "Paste Link",
                    active: sourceMode == .link
                ) {
                    sourceMode = .link
                }
                sourceTabButton(
                    icon: "folder",
                    title: isVi ? "Từ máy (Tệp / Ảnh)" : "From Device",
                    active: sourceMode == .device
                ) {
                    sourceMode = .device
                }
            }
            .padding(4)
            .background(Color(hex: "141414"))
            .cornerRadius(8)

            if sourceMode == .link {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        TextField(
                            isVi ? "Dán link .m3u8 hoặc .mp4 vào đây..." : "Paste .m3u8 or .mp4 URL...",
                            text: $videoURLString
                        )
                        .font(.lcRegular(14))
                        .foregroundColor(.white)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)

                        if !videoURLString.isEmpty {
                            Button {
                                videoURLString = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(Color.lcMuted)
                            }
                            .buttonStyle(.plain)
                        }

                        Button {
                            if let clip = UIPasteboard.general.string?.trimmingCharacters(in: .whitespacesAndNewlines),
                               !clip.isEmpty {
                                videoURLString = clip
                            }
                        } label: {
                            Text(isVi ? "Dán" : "Paste")
                                .font(.lcBold(12))
                                .foregroundColor(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Color.lcRed)
                                .cornerRadius(5)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(Color(hex: "2B2B2B"))
                    .cornerRadius(6)

                    HStack {
                        if let badge = detectedFormatBadge {
                            Label(
                                isVi ? "Link hợp lệ • \(badge)" : "Valid • \(badge)",
                                systemImage: "checkmark.circle.fill"
                            )
                            .font(.lcSemiBold(11.5))
                            .foregroundColor(.green)
                        } else {
                            Text(isVi ? "Hỗ trợ .m3u8 (HLS), .mp4, .mov" : "Supports .m3u8 (HLS), .mp4, .mov")
                                .font(.lcRegular(11.5))
                                .foregroundColor(Color.lcMuted)
                        }
                        Spacer()
                        Menu {
                            ForEach(MockData.sampleStreamURLs) { sample in
                                Button(sample.name) {
                                    videoURLString = sample.url
                                }
                            }
                        } label: {
                            Text(isVi ? "Dùng link mẫu ▾" : "Sample URL ▾")
                                .font(.lcSemiBold(11.5))
                                .foregroundColor(.white.opacity(0.85))
                        }
                    }
                }
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    if let sizeText = LocalVideoStore.fileSizeDescription(filename: localVideoFilename) {
                        HStack(spacing: 10) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.title3)
                                .foregroundColor(.green)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(isVi ? "Đã đính kèm video từ máy" : "Local Video Attached")
                                    .font(.lcSemiBold(13.5))
                                    .foregroundColor(.white)
                                Text("\(localVideoFilename.suffix(14)) • \(sizeText)")
                                    .font(.lcRegular(11.5))
                                    .foregroundColor(Color.lcMuted)
                            }
                            Spacer()
                            Button(role: .destructive) {
                                LocalVideoStore.deleteVideo(filename: localVideoFilename)
                                localVideoFilename = ""
                            } label: {
                                Image(systemName: "trash")
                                    .foregroundColor(.lcRed)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(10)
                        .background(Color.green.opacity(0.14))
                        .cornerRadius(6)
                    }

                    if isImportingVideo {
                        HStack(spacing: 10) {
                            ProgressView().tint(.lcRed)
                            Text(isVi ? "Đang sao chép video..." : "Importing video...")
                                .font(.lcRegular(12.5))
                                .foregroundColor(Color.lcMuted)
                        }
                    }

                    HStack(spacing: 10) {
                        Button {
                            importError = nil
                            showFileImporter = true
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "folder.badge.plus")
                                    .foregroundColor(.lcRed)
                                Text(isVi ? "Chọn từ Tệp" : "From Files")
                                    .font(.lcSemiBold(13))
                                    .foregroundColor(.white)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color(hex: "2B2B2B"))
                            .cornerRadius(6)
                        }
                        .buttonStyle(.plain)
                        .disabled(isImportingVideo)

                        PhotosPicker(selection: $pickedVideoItem, matching: .videos) {
                            HStack(spacing: 8) {
                                Image(systemName: "film.stack")
                                    .foregroundColor(.lcRed)
                                Text(isVi ? "Thư viện ảnh" : "Photos")
                                    .font(.lcSemiBold(13))
                                    .foregroundColor(.white)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color(hex: "2B2B2B"))
                            .cornerRadius(6)
                        }
                        .buttonStyle(.plain)
                        .disabled(isImportingVideo)
                    }

                    if let importError {
                        Text(importError)
                            .font(.lcRegular(12))
                            .foregroundColor(.lcRed)
                    }
                }
            }
        }
        .onAppear {
            if !localVideoFilename.isEmpty && videoURLString.isEmpty {
                sourceMode = .device
            }
        }
        .fileImporter(
            isPresented: $showFileImporter,
            allowedContentTypes: [.movie, .mpeg4Movie, .quickTimeMovie, .avi],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                guard let url = urls.first else { return }
                isImportingVideo = true
                importError = nil
                Task.detached(priority: .userInitiated) {
                    let saved = LocalVideoStore.copyVideo(from: url)
                    let mins = saved != nil ? await LocalVideoStore.durationMinutes(filename: saved!) : nil
                    await MainActor.run {
                        isImportingVideo = false
                        if let saved {
                            if !localVideoFilename.isEmpty {
                                LocalVideoStore.deleteVideo(filename: localVideoFilename)
                            }
                            localVideoFilename = saved
                            if let mins { onDetectedDurationMinutes(mins) }
                        } else {
                            importError = isVi ? "Không thể nhập tệp video này." : "Failed to import video file."
                        }
                    }
                }
            case .failure(let err):
                importError = err.localizedDescription
            }
        }
        .onChange(of: pickedVideoItem) { newItem in
            guard let newItem else { return }
            isImportingVideo = true
            importError = nil
            Task {
                do {
                    if let picked = try await newItem.loadTransferable(type: PickedMovieFile.self) {
                        let mins = await LocalVideoStore.durationMinutes(filename: picked.filename)
                        await MainActor.run {
                            if !localVideoFilename.isEmpty {
                                LocalVideoStore.deleteVideo(filename: localVideoFilename)
                            }
                            localVideoFilename = picked.filename
                            if let mins { onDetectedDurationMinutes(mins) }
                            isImportingVideo = false
                            pickedVideoItem = nil
                        }
                    } else {
                        await MainActor.run {
                            isImportingVideo = false
                            pickedVideoItem = nil
                            importError = isVi ? "Không đọc được video từ Thư viện ảnh." : "Could not load video from Photos."
                        }
                    }
                } catch {
                    await MainActor.run {
                        isImportingVideo = false
                        pickedVideoItem = nil
                        importError = error.localizedDescription
                    }
                }
            }
        }
    }

    private func sourceTabButton(icon: String, title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12.5, weight: .semibold))
                Text(title)
                    .font(.lcSemiBold(12.5))
            }
            .foregroundColor(active ? .white : Color.lcMuted)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(active ? Color(hex: "333333") : Color.clear)
            .cornerRadius(6)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Form Đăng / Chỉnh sửa phim siêu dễ thao tác (Chuẩn Netflix Dark OLED)

struct MovieEditorView: View {
    struct EpisodeDraft: Identifiable {
        let id = UUID()
        let isNew: Bool
        let episode: Episode
    }

    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss

    let existingMovie: Movie?

    @State private var title: String
    @State private var tagline: String
    @State private var yearText: String
    @State private var rating: String
    @State private var genre: String
    @State private var duration: String
    @State private var overview: String
    @State private var cast: String
    @State private var creator: String
    @State private var movieType: MovieType
    @State private var videoURLString: String
    @State private var localVideoFilename: String
    @State private var episodes: [Episode]
    @State private var posterURLString: String
    @State private var backdropURLString: String
    @State private var localPosterFilename: String
    @State private var localBannerFilename: String
    @State private var trailerURLString: String
    @State private var selectedPreset: ColorPreset
    @State private var isTop10: Bool
    @State private var isRecentlyAdded: Bool
    @State private var isOnlyOnLyCute: Bool

    // Trạng thái thao tác nhanh
    @State private var quickEpSeason: Int = 1
    @State private var quickEpTitle: String = ""
    @State private var quickEpURL: String = ""
    @State private var showBulkImport = false
    @State private var bulkLinksText = ""
    @State private var showAdvanced = false

    @State private var bannerPhotoItem: PhotosPickerItem?
    @State private var posterPhotoItem: PhotosPickerItem?
    @State private var previewTrailerRequest: TrailerPlaybackRequest?
    @State private var episodeDraft: EpisodeDraft?
    @State private var errorMessage: String?

    private let ratings = ["P", "K", "T13", "T16", "T18"]
    private let quickGenresVi = ["Hành động", "Anime", "Kinh dị", "Giật gân", "Viễn tưởng", "Tình cảm", "Hài hước", "Chính kịch", "Gia đình", "Tội phạm", "Chiến tranh", "Tài liệu"]
    private let quickGenresEn = ["Action", "Anime", "Horror", "Thriller", "Sci-Fi", "Romance", "Comedy", "Drama", "Family", "Crime", "War", "Documentary"]

    private let sampleYouTubeTrailers: [SampleStream] = [
        SampleStream(name: "Big Buck Bunny (YouTube)", url: "https://www.youtube.com/watch?v=YE7VzlLtp-4"),
        SampleStream(name: "Sintel Trailer (YouTube)", url: "https://www.youtube.com/watch?v=eRsGyueVLvQ"),
        SampleStream(name: "Tears of Steel (YouTube)", url: "https://www.youtube.com/watch?v=R6MlUcmOul8")
    ]

    init(existingMovie: Movie?) {
        self.existingMovie = existingMovie
        let m = existingMovie
        _title = State(initialValue: m?.title ?? "")
        _tagline = State(initialValue: m?.tagline ?? "")
        _yearText = State(initialValue: String(m?.year ?? Calendar.current.component(.year, from: Date())))
        _rating = State(initialValue: m?.rating ?? "T16")
        _genre = State(initialValue: m?.genre ?? "Hành động")
        _duration = State(initialValue: m?.duration ?? "95p")
        _overview = State(initialValue: m?.overview ?? "")
        _cast = State(initialValue: m?.cast ?? "")
        _creator = State(initialValue: m?.creator ?? "")
        _movieType = State(initialValue: m?.type ?? .single)
        _videoURLString = State(initialValue: m?.videoURLString ?? "")
        _localVideoFilename = State(initialValue: m?.localVideoFilename ?? "")
        _episodes = State(initialValue: m?.sortedEpisodes ?? [])
        _posterURLString = State(initialValue: m?.posterURLString ?? "")
        _backdropURLString = State(initialValue: m?.backdropURLString ?? "")
        _localPosterFilename = State(initialValue: m?.localPosterFilename ?? "")
        _localBannerFilename = State(initialValue: m?.localBannerFilename ?? "")
        _trailerURLString = State(initialValue: m?.trailerURLString ?? "")
        _isTop10 = State(initialValue: m?.isTop10 ?? false)
        _isRecentlyAdded = State(initialValue: m?.isRecentlyAdded ?? true)
        _isOnlyOnLyCute = State(initialValue: m?.isOnlyOnLyCute ?? true)

        let matchedPreset = ColorPreset.allCases.first { $0.hexes == m?.colorHexes } ?? .crimson
        _selectedPreset = State(initialValue: matchedPreset)
    }

    private var detectedYouTubeID: String? {
        YouTubeHelper.extractVideoID(from: trailerURLString)
    }

    private var nextEpisodeNumberInQuickSeason: Int {
        (episodes.filter { $0.season == quickEpSeason }.map(\.number).max() ?? 0) + 1
    }

    var body: some View {
        let l10n = store.l10n
        let isVi = store.language == .vi
        let genres = isVi ? quickGenresVi : quickGenresEn

        NavigationStack {
            ZStack(alignment: .bottom) {
                Color.black.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        // 1. LIVE NETFLIX PREVIEW CARD (chạm để chọn ảnh bìa ngay)
                        livePreviewHeader(isVi: isVi)

                        // 2. LOẠI PHIM + TÊN PHIM + THỂ LOẠI 1 CHẠM
                        editorCard {
                            VStack(alignment: .leading, spacing: 12) {
                                // Chọn Phim lẻ / Phim bộ rõ ràng
                                HStack(spacing: 8) {
                                    formatChip(
                                        icon: "film",
                                        title: isVi ? "Phim lẻ" : "Movie",
                                        active: movieType == .single
                                    ) {
                                        movieType = .single
                                    }
                                    formatChip(
                                        icon: "rectangle.stack",
                                        title: isVi ? "Phim bộ (Series)" : "Series",
                                        active: movieType == .series
                                    ) {
                                        movieType = .series
                                    }
                                }

                                // Tên phim
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(isVi ? "Tên phim *" : "Movie Title *")
                                        .font(.lcSemiBold(12))
                                        .foregroundColor(Color.lcMuted)
                                    TextField(isVi ? "VD: Đặc Nhiệm: Sư Tử Cái" : "e.g. Lioness", text: $title)
                                        .font(.lcSemiBold(15.5))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 12)
                                        .frame(height: 46)
                                        .background(Color(hex: "2B2B2B"))
                                        .cornerRadius(6)
                                }

                                // Chọn nhanh Thể loại bằng chip (hoặc gõ tay)
                                VStack(alignment: .leading, spacing: 7) {
                                    Text(isVi ? "Thể loại (chạm để chọn nhanh)" : "Genre (tap to pick)")
                                        .font(.lcSemiBold(12))
                                        .foregroundColor(Color.lcMuted)

                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 7) {
                                            ForEach(genres, id: \.self) { g in
                                                let active = genre.caseInsensitiveCompare(g) == .orderedSame
                                                Button {
                                                    genre = g
                                                } label: {
                                                    Text(g)
                                                        .font(.lcSemiBold(12.5))
                                                        .foregroundColor(active ? .black : .white)
                                                        .padding(.horizontal, 12)
                                                        .padding(.vertical, 6.5)
                                                        .background(active ? Color.white : Color(hex: "2B2B2B"))
                                                        .clipShape(Capsule())
                                                }
                                                .buttonStyle(.plain)
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // 3. NGUỒN VIDEO (DÁN LINK CỰC NHANH HOẶC CHỌN TỪ MÁY)
                        editorCard {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Label(
                                        movieType == .single
                                            ? (isVi ? "Nguồn phát phim *" : "Video Source *")
                                            : (isVi ? "Danh sách tập (\(episodes.count) tập) *" : "Episodes (\(episodes.count)) *"),
                                        systemImage: movieType == .single ? "play.rectangle.fill" : "list.number"
                                    )
                                    .font(.lcBold(14.5))
                                    .foregroundColor(.white)

                                    Spacer()

                                    if movieType == .series {
                                        Button {
                                            withAnimation { showBulkImport.toggle() }
                                        } label: {
                                            Text(isVi ? "⚡ Nhập nhiều link" : "⚡ Bulk Paste")
                                                .font(.lcSemiBold(11.5))
                                                .foregroundColor(.lcRed)
                                                .padding(.horizontal, 9)
                                                .padding(.vertical, 5)
                                                .background(Color.lcRed.opacity(0.16))
                                                .cornerRadius(5)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }

                                if movieType == .single {
                                    VideoUploadSectionView(
                                        localVideoFilename: $localVideoFilename,
                                        videoURLString: $videoURLString
                                    ) { mins in
                                        duration = "\(mins)p"
                                    }
                                } else {
                                    seriesEpisodesQuickBlock(isVi: isVi, l10n: l10n)
                                }
                            }
                        }

                        // 4. ẢNH BÌA & TRAILER YOUTUBE (1 CHẠM DÁN LINK HOẶC CHỌN ẢNH)
                        editorCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Label(isVi ? "Ảnh bìa & Trailer (tùy chọn)" : "Artwork & Trailer (optional)", systemImage: "photo.on.rectangle")
                                    .font(.lcBold(14.5))
                                    .foregroundColor(.white)

                                HStack(spacing: 8) {
                                    PhotosPicker(selection: $bannerPhotoItem, matching: .images) {
                                        Label(isVi ? "Chọn Banner" : "Pick Banner", systemImage: "photo.badge.plus")
                                            .font(.lcSemiBold(12.5))
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 10)
                                            .background(Color(hex: "2B2B2B"))
                                            .foregroundColor(.white)
                                            .cornerRadius(6)
                                    }
                                    .buttonStyle(.plain)

                                    PhotosPicker(selection: $posterPhotoItem, matching: .images) {
                                        Label(isVi ? "Chọn Poster" : "Pick Poster", systemImage: "rectangle.portrait.badge.plus")
                                            .font(.lcSemiBold(12.5))
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 10)
                                            .background(Color(hex: "2B2B2B"))
                                            .foregroundColor(.white)
                                            .cornerRadius(6)
                                    }
                                    .buttonStyle(.plain)
                                }

                                // Dán nhanh link ảnh bìa
                                pasteableField(
                                    placeholder: isVi ? "Link ảnh bìa (https://...)" : "Banner/Poster image URL...",
                                    text: $backdropURLString,
                                    pasteLabel: isVi ? "Dán" : "Paste"
                                )

                                // Dán nhanh Trailer YouTube
                                pasteableField(
                                    placeholder: isVi ? "Link Trailer YouTube (tùy chọn)" : "YouTube Trailer URL (optional)",
                                    text: $trailerURLString,
                                    pasteLabel: isVi ? "Dán" : "Paste"
                                )

                                if let ytID = detectedYouTubeID {
                                    HStack(spacing: 10) {
                                        Label("YouTube OK • \(ytID)", systemImage: "checkmark.circle.fill")
                                            .font(.lcSemiBold(12))
                                            .foregroundColor(.green)
                                        Spacer()
                                        Button {
                                            previewTrailerRequest = TrailerPlaybackRequest(
                                                movieId: existingMovie?.id ?? UUID(),
                                                movieTitle: title.isEmpty ? "Trailer" : title,
                                                trailerURLString: trailerURLString
                                            )
                                        } label: {
                                            Text(isVi ? "▶ Xem thử" : "▶ Preview")
                                                .font(.lcBold(11.5))
                                                .foregroundColor(.white)
                                                .padding(.horizontal, 10)
                                                .padding(.vertical, 5)
                                                .background(Color.lcRed)
                                                .cornerRadius(4)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }

                        // 5. TÙY CHỌN NÂNG CAO (Mặc định thu gọn cho màn hình cực thoáng)
                        editorCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Button {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        showAdvanced.toggle()
                                    }
                                } label: {
                                    HStack {
                                        Label(
                                            isVi ? "Tùy chọn nâng cao (Mô tả, Diễn viên, TOP 10...)" : "More Options (Synopsis, Cast, TOP 10...)",
                                            systemImage: "slider.horizontal.3"
                                        )
                                        .font(.lcSemiBold(13.5))
                                        .foregroundColor(.white.opacity(0.9))
                                        Spacer()
                                        Image(systemName: showAdvanced ? "chevron.up" : "chevron.down")
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundColor(Color.lcMuted)
                                    }
                                }
                                .buttonStyle(.plain)

                                if showAdvanced {
                                    VStack(alignment: .leading, spacing: 12) {
                                        // Năm + Độ tuổi + Thời lượng trên 1 hàng gọn
                                        HStack(spacing: 8) {
                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(isVi ? "Năm" : "Year")
                                                    .font(.lcRegular(11))
                                                    .foregroundColor(Color.lcMuted)
                                                TextField("2026", text: $yearText)
                                                    .keyboardType(.numberPad)
                                                    .font(.lcSemiBold(14))
                                                    .foregroundColor(.white)
                                                    .padding(.horizontal, 10)
                                                    .frame(height: 40)
                                                    .background(Color(hex: "2B2B2B"))
                                                    .cornerRadius(6)
                                            }

                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(isVi ? "Độ tuổi" : "Rating")
                                                    .font(.lcRegular(11))
                                                    .foregroundColor(Color.lcMuted)
                                                Menu {
                                                    ForEach(ratings, id: \.self) { r in
                                                        Button(r) { rating = r }
                                                    }
                                                } label: {
                                                    HStack {
                                                        Text(rating).font(.lcSemiBold(14)).foregroundColor(.white)
                                                        Spacer()
                                                        Image(systemName: "chevron.down").font(.caption2).foregroundColor(Color.lcMuted)
                                                    }
                                                    .padding(.horizontal, 10)
                                                    .frame(height: 40)
                                                    .background(Color(hex: "2B2B2B"))
                                                    .cornerRadius(6)
                                                }
                                            }

                                            if movieType == .single {
                                                VStack(alignment: .leading, spacing: 4) {
                                                    Text(isVi ? "Thời lượng" : "Duration")
                                                        .font(.lcRegular(11))
                                                        .foregroundColor(Color.lcMuted)
                                                    TextField("95p", text: $duration)
                                                        .font(.lcSemiBold(14))
                                                        .foregroundColor(.white)
                                                        .padding(.horizontal, 10)
                                                        .frame(height: 40)
                                                        .background(Color(hex: "2B2B2B"))
                                                        .cornerRadius(6)
                                                }
                                            }
                                        }

                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(isVi ? "Mô tả nội dung" : "Synopsis")
                                                .font(.lcRegular(11.5))
                                                .foregroundColor(Color.lcMuted)
                                            TextField(
                                                isVi ? "Tóm tắt ngắn gọn nội dung phim..." : "Short movie description...",
                                                text: $overview,
                                                axis: .vertical
                                            )
                                            .lineLimit(3...6)
                                            .font(.lcRegular(13.5))
                                            .foregroundColor(.white)
                                            .padding(10)
                                            .background(Color(hex: "2B2B2B"))
                                            .cornerRadius(6)
                                        }

                                        pasteableField(
                                            placeholder: isVi ? "Link ảnh Poster dọc riêng (tùy chọn)" : "Separate Portrait Poster URL",
                                            text: $posterURLString,
                                            pasteLabel: isVi ? "Dán" : "Paste"
                                        )

                                        TextField(isVi ? "Diễn viên (tùy chọn)" : "Cast (optional)", text: $cast)
                                            .font(.lcRegular(13.5))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 12)
                                            .frame(height: 42)
                                            .background(Color(hex: "2B2B2B"))
                                            .cornerRadius(6)

                                        TextField(isVi ? "Đạo diễn / Khẩu hiệu (tùy chọn)" : "Director / Tagline", text: $creator)
                                            .font(.lcRegular(13.5))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 12)
                                            .frame(height: 42)
                                            .background(Color(hex: "2B2B2B"))
                                            .cornerRadius(6)

                                        // Chọn màu bìa mặc định bằng chấm màu 1 chạm
                                        VStack(alignment: .leading, spacing: 6) {
                                            Text(isVi ? "Tông màu bìa mặc định" : "Default Cover Tone")
                                                .font(.lcRegular(11.5))
                                                .foregroundColor(Color.lcMuted)
                                            HStack(spacing: 12) {
                                                ForEach(ColorPreset.allCases) { preset in
                                                    Button {
                                                        selectedPreset = preset
                                                    } label: {
                                                        Circle()
                                                            .fill(Color(hex: preset.hexes[0]))
                                                            .frame(width: 28, height: 28)
                                                            .overlay(
                                                                Circle()
                                                                    .stroke(Color.white, lineWidth: selectedPreset == preset ? 2.5 : 0)
                                                            )
                                                    }
                                                    .buttonStyle(.plain)
                                                }
                                            }
                                        }

                                        // Các nhãn hiển thị
                                        VStack(spacing: 8) {
                                            Toggle("TOP 10", isOn: $isTop10).tint(.lcRed)
                                            Toggle(l10n.recentlyAdded, isOn: $isRecentlyAdded).tint(.lcRed)
                                            Toggle(l10n.onlyOnLyCute, isOn: $isOnlyOnLyCute).tint(.lcRed)
                                        }
                                        .font(.lcMedium(13.5))
                                        .foregroundColor(.white)
                                    }
                                    .padding(.top, 4)
                                }
                            }
                        }

                        if let err = errorMessage {
                            HStack(spacing: 8) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundColor(.lcRed)
                                Text(err)
                                    .font(.lcMedium(13))
                                    .foregroundColor(.white)
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.lcRed.opacity(0.22))
                            .cornerRadius(8)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .padding(.bottom, 96)
                }

                // NÚT ĐĂNG PHIM ĐỎ CỐ ĐỊNH DƯỚI ĐÁY (1 CHẠM NGÓN CÁI)
                VStack(spacing: 0) {
                    Rectangle().fill(Color.white.opacity(0.08)).frame(height: 0.6)
                    Button {
                        saveMovie()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: existingMovie == nil ? "plus.circle.fill" : "checkmark.circle.fill")
                            Text(existingMovie == nil
                                 ? (isVi ? "Đăng phim ngay" : "Publish Movie")
                                 : l10n.save)
                                .font(.lcBold(16))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(Color.lcRed)
                        .foregroundColor(.white)
                        .cornerRadius(6)
                    }
                    .buttonStyle(LiquidGlassPressStyle())
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .padding(.bottom, 12)
                }
                .background(Color(hex: "0D0D0D").opacity(0.96).ignoresSafeArea(edges: .bottom))
            }
            .navigationTitle(existingMovie == nil ? l10n.postTitle : l10n.editTitleHeader)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(l10n.cancel) { dismiss() }
                        .foregroundColor(.white)
                }
            }
            .onChange(of: bannerPhotoItem) { newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self),
                       let filename = LocalImageStore.saveImageData(data, maxDimension: 1280) {
                        await MainActor.run { localBannerFilename = filename }
                    }
                }
            }
            .onChange(of: posterPhotoItem) { newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self),
                       let filename = LocalImageStore.saveImageData(data, maxDimension: 960) {
                        await MainActor.run { localPosterFilename = filename }
                    }
                }
            }
            .sheet(item: $episodeDraft) { draft in
                EpisodeEditorView(episode: draft.episode, isNew: draft.isNew) { savedEp in
                    if draft.isNew {
                        episodes.append(savedEp)
                    } else if let idx = episodes.firstIndex(where: { $0.id == savedEp.id }) {
                        episodes[idx] = savedEp
                    }
                }
            }
            .fullScreenCover(item: $previewTrailerRequest) { req in
                YouTubeTrailerSheetView(request: req)
            }
        }
    }

    // MARK: - Live Preview Header

    private func livePreviewHeader(isVi: Bool) -> some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(
                colors: selectedPreset.hexes.map { Color(hex: $0) },
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            SmartArtworkImage(
                localFilename: localBannerFilename.isEmpty ? localPosterFilename : localBannerFilename,
                remoteURL: URL(string: backdropURLString.trimmingCharacters(in: .whitespacesAndNewlines))
                    ?? URL(string: posterURLString.trimmingCharacters(in: .whitespacesAndNewlines))
                    ?? detectedYouTubeID.flatMap { YouTubeHelper.thumbnailURL(videoID: $0) }
            )

            LinearGradient(
                colors: [.black.opacity(0.15), .black.opacity(0.88)],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    NetflixRibbonMark(size: 13)
                    Text(movieType == .series ? "SERIES" : "FILM")
                        .font(.lcBold(9.5))
                        .tracking(2.4)
                        .foregroundColor(.white.opacity(0.85))
                    if isTop10 {
                        Text("TOP 10")
                            .font(.system(size: 8.5, weight: .black))
                            .foregroundColor(.white)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(Color.lcRed)
                            .cornerRadius(2)
                    }
                }
                Text(title.trimmingCharacters(in: .whitespaces).isEmpty
                     ? (isVi ? "XEM TRƯỚC TÊN PHIM" : "MOVIE TITLE PREVIEW")
                     : title.uppercased())
                    .font(.lcPosterTitle(24))
                    .foregroundColor(.white)
                    .lineLimit(1)
                Text("\(yearText.isEmpty ? "2026" : yearText) • \(rating) • \(genre.isEmpty ? "LyCute" : genre)")
                    .font(.lcRegular(11.5))
                    .foregroundColor(.white.opacity(0.78))
            }
            .padding(14)
        }
        .frame(height: 142)
        .frame(maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(Color.white.opacity(0.14), lineWidth: 0.8)
        )
    }

    // MARK: - Series Inline Quick Episode Add + Bulk Paste

    private func seriesEpisodesQuickBlock(isVi: Bool, l10n: L10n) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if showBulkImport {
                VStack(alignment: .leading, spacing: 8) {
                    Text(isVi
                         ? "Dán nhiều link tập (mỗi dòng 1 link .m3u8 / .mp4):"
                         : "Paste multiple episode URLs (1 URL per line):")
                        .font(.lcSemiBold(12))
                        .foregroundColor(Color.lcMuted)

                    TextEditor(text: $bulkLinksText)
                        .font(.lcRegular(12.5))
                        .frame(minHeight: 86)
                        .scrollContentBackground(.hidden)
                        .padding(8)
                        .background(Color(hex: "2B2B2B"))
                        .cornerRadius(6)
                        .foregroundColor(.white)

                    HStack(spacing: 8) {
                        Button {
                            if let clip = UIPasteboard.general.string {
                                bulkLinksText = clip
                            }
                        } label: {
                            Text(isVi ? "Dán danh sách" : "Paste List")
                                .font(.lcSemiBold(12.5))
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color(hex: "333333"))
                                .cornerRadius(5)
                        }
                        .buttonStyle(.plain)

                        Button {
                            importBulkEpisodes(isVi: isVi)
                        } label: {
                            Text(isVi ? "Tạo tập tự động" : "Auto-Add Episodes")
                                .font(.lcBold(12.5))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(Color.lcRed)
                                .cornerRadius(5)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(10)
                .background(Color(hex: "121212"))
                .cornerRadius(8)
            }

            // Ô thêm nhanh 1 tập ngay tại chỗ (không cần mở popup)
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Menu {
                        ForEach(1...10, id: \.self) { s in
                            Button(isVi ? "Phần \(s)" : "Season \(s)") { quickEpSeason = s }
                        }
                    } label: {
                        Text(isVi ? "P\(quickEpSeason) ▾" : "S\(quickEpSeason) ▾")
                            .font(.lcBold(12.5))
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .frame(height: 38)
                            .background(Color(hex: "2B2B2B"))
                            .cornerRadius(6)
                    }

                    TextField(
                        isVi ? "Tên tập (VD: Tập \(nextEpisodeNumberInQuickSeason))" : "Episode \(nextEpisodeNumberInQuickSeason)",
                        text: $quickEpTitle
                    )
                    .font(.lcRegular(13.5))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .frame(height: 38)
                    .background(Color(hex: "2B2B2B"))
                    .cornerRadius(6)
                }

                HStack(spacing: 8) {
                    TextField(
                        isVi ? "Dán link video tập này (.m3u8 / .mp4)..." : "Paste episode URL...",
                        text: $quickEpURL
                    )
                    .font(.lcRegular(13.5))
                    .foregroundColor(.white)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .keyboardType(.URL)
                    .padding(.horizontal, 10)
                    .frame(height: 38)
                    .background(Color(hex: "2B2B2B"))
                    .cornerRadius(6)

                    Button {
                        if let clip = UIPasteboard.general.string?.trimmingCharacters(in: .whitespacesAndNewlines),
                           !clip.isEmpty {
                            quickEpURL = clip
                        }
                    } label: {
                        Text(isVi ? "Dán" : "Paste")
                            .font(.lcBold(12))
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .frame(height: 38)
                            .background(Color(hex: "333333"))
                            .cornerRadius(6)
                    }
                    .buttonStyle(.plain)

                    Button {
                        addQuickEpisode(isVi: isVi)
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 38, height: 38)
                            .background(Color.lcRed)
                            .cornerRadius(6)
                    }
                    .buttonStyle(.plain)
                }

                // Nút mở form chi tiết nếu muốn tải tập từ Tệp / Thư viện ảnh
                Button {
                    let nextNum = nextEpisodeNumberInQuickSeason
                    let draftEp = Episode(
                        season: quickEpSeason,
                        number: nextNum,
                        title: isVi ? "Tập \(nextNum)" : "Episode \(nextNum)",
                        duration: "45p",
                        durationMinutes: 45
                    )
                    episodeDraft = EpisodeDraft(isNew: true, episode: draftEp)
                } label: {
                    Label(
                        isVi ? "Hoặc thêm tập từ Tệp / Thư viện ảnh..." : "Or add episode from Files / Photos...",
                        systemImage: "folder.badge.plus"
                    )
                    .font(.lcSemiBold(12))
                    .foregroundColor(.white.opacity(0.8))
                }
                .buttonStyle(.plain)
                .padding(.top, 2)
            }

            // Danh sách các tập đã thêm
            if !episodes.isEmpty {
                let sorted = episodes.sorted {
                    $0.season != $1.season ? $0.season < $1.season : $0.number < $1.number
                }
                VStack(spacing: 8) {
                    ForEach(sorted) { ep in
                        HStack(spacing: 10) {
                            Text(ep.shortCode)
                                .font(.lcBold(11))
                                .foregroundColor(.white)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 4)
                                .background(Color.lcRed.opacity(0.85))
                                .cornerRadius(4)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(ep.title)
                                    .font(.lcSemiBold(13.5))
                                    .foregroundColor(.white)
                                    .lineLimit(1)
                                Text(ep.isLocalVideo ? (isVi ? "Video từ máy" : "Local Video") : ep.videoURLString)
                                    .font(.lcRegular(11))
                                    .foregroundColor(Color.lcMuted)
                                    .lineLimit(1)
                            }

                            Spacer()

                            Button {
                                episodeDraft = EpisodeDraft(isNew: false, episode: ep)
                            } label: {
                                Image(systemName: "pencil")
                                    .font(.system(size: 13))
                                    .foregroundColor(.white.opacity(0.8))
                                    .frame(width: 30, height: 30)
                                    .background(Color(hex: "2B2B2B"))
                                    .cornerRadius(5)
                            }
                            .buttonStyle(.plain)

                            Button {
                                LocalVideoStore.deleteVideo(filename: ep.localVideoFilename)
                                episodes.removeAll { $0.id == ep.id }
                            } label: {
                                Image(systemName: "trash")
                                    .font(.system(size: 13))
                                    .foregroundColor(.lcRed)
                                    .frame(width: 30, height: 30)
                                    .background(Color(hex: "2B2B2B"))
                                    .cornerRadius(5)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(8)
                        .background(Color(hex: "121212"))
                        .cornerRadius(6)
                    }
                }
                .padding(.top, 4)
            }
        }
    }

    private func addQuickEpisode(isVi: Bool) {
        let cleanURL = quickEpURL.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanURL.isEmpty, URL(string: cleanURL) != nil else {
            errorMessage = isVi ? "Vui lòng dán link video hợp lệ cho tập này." : "Please paste a valid episode URL."
            return
        }
        errorMessage = nil
        let nextNum = nextEpisodeNumberInQuickSeason
        let epName = quickEpTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let ep = Episode(
            season: quickEpSeason,
            number: nextNum,
            title: epName.isEmpty ? (isVi ? "Tập \(nextNum)" : "Episode \(nextNum)") : epName,
            duration: "45p",
            durationMinutes: 45,
            videoURLString: cleanURL
        )
        episodes.append(ep)
        quickEpTitle = ""
        quickEpURL = ""
    }

    private func importBulkEpisodes(isVi: Bool) {
        let lines = bulkLinksText
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && URL(string: $0) != nil }

        guard !lines.isEmpty else {
            errorMessage = isVi ? "Không tìm thấy link hợp lệ trong danh sách." : "No valid URLs found."
            return
        }
        errorMessage = nil
        var nextNum = nextEpisodeNumberInQuickSeason
        for link in lines {
            episodes.append(Episode(
                season: quickEpSeason,
                number: nextNum,
                title: isVi ? "Tập \(nextNum)" : "Episode \(nextNum)",
                duration: "45p",
                durationMinutes: 45,
                videoURLString: link
            ))
            nextNum += 1
        }
        bulkLinksText = ""
        showBulkImport = false
    }

    // MARK: - Reusable Clean Dark Helpers

    private func editorCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(hex: "1A1A1A"))
            .cornerRadius(10)
    }

    private func formatChip(icon: String, title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .semibold))
                Text(title)
                    .font(.lcBold(13.5))
            }
            .foregroundColor(active ? .black : .white)
            .frame(maxWidth: .infinity)
            .frame(height: 40)
            .background(active ? Color.white : Color(hex: "2B2B2B"))
            .cornerRadius(6)
        }
        .buttonStyle(.plain)
    }

    private func pasteableField(placeholder: String, text: Binding<String>, pasteLabel: String) -> some View {
        HStack(spacing: 8) {
            TextField(placeholder, text: text)
                .font(.lcRegular(13.5))
                .foregroundColor(.white)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .keyboardType(.URL)

            if !text.wrappedValue.isEmpty {
                Button {
                    text.wrappedValue = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(Color.lcMuted)
                }
                .buttonStyle(.plain)
            }

            Button {
                if let clip = UIPasteboard.general.string?.trimmingCharacters(in: .whitespacesAndNewlines),
                   !clip.isEmpty {
                    text.wrappedValue = clip
                }
            } label: {
                Text(pasteLabel)
                    .font(.lcSemiBold(11.5))
                    .foregroundColor(.white)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(Color(hex: "3D3D3D"))
                    .cornerRadius(4)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .frame(height: 42)
        .background(Color(hex: "2B2B2B"))
        .cornerRadius(6)
    }

    // MARK: - Save Movie

    private func saveMovie() {
        let isVi = store.language == .vi
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanTitle.isEmpty else {
            errorMessage = isVi ? "Vui lòng nhập tên phim." : "Please enter a title."
            return
        }
        let cleanGenre = genre.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalGenre = cleanGenre.isEmpty ? (isVi ? "Tổng hợp" : "General") : cleanGenre
        let parsedYear = Int(yearText.trimmingCharacters(in: .whitespacesAndNewlines))
            ?? Calendar.current.component(.year, from: Date())
        let cleanOverview = overview.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanVideo = videoURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanTrailer = trailerURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        let hasLocal = LocalVideoStore.existingFileURL(filename: localVideoFilename) != nil

        // Nếu đang ở chế độ Phim bộ mà người dùng đã dán link tập ở ô nhanh nhưng quên bấm +, tự thêm luôn!
        if movieType == .series && !quickEpURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            addQuickEpisode(isVi: isVi)
        }

        if movieType == .single {
            guard hasLocal || (!cleanVideo.isEmpty && URL(string: cleanVideo) != nil) else {
                errorMessage = isVi
                    ? "Vui lòng dán link video (.m3u8 / .mp4) hoặc chọn video từ máy."
                    : "Please paste a video URL or pick a video from your device."
                return
            }
        } else {
            guard !episodes.isEmpty else {
                errorMessage = isVi
                    ? "Phim bộ cần ít nhất 1 tập. Dán link tập ở trên rồi bấm +."
                    : "Series requires at least 1 episode."
                return
            }
        }

        let sortedEps = episodes.sorted {
            $0.season != $1.season ? $0.season < $1.season : $0.number < $1.number
        }
        let parsedMins = Int(duration.filter(\.isNumber)) ?? 90
        let finalDuration = movieType == .series
            ? "\(sortedEps.count) tập"
            : (duration.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "90p" : duration.trimmingCharacters(in: .whitespacesAndNewlines))

        let cleanBanner = backdropURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanPoster = posterURLString.trimmingCharacters(in: .whitespacesAndNewlines)

        let movie = Movie(
            id: existingMovie?.id ?? UUID(),
            title: cleanTitle,
            tagline: tagline.trimmingCharacters(in: .whitespacesAndNewlines),
            year: parsedYear,
            rating: rating,
            genre: finalGenre,
            tags: [movieType == .series ? "Series" : (isVi ? "Phim dài" : "Movie"), finalGenre],
            duration: finalDuration,
            durationMinutes: max(1, parsedMins),
            overview: cleanOverview.isEmpty ? (isVi ? "Chưa có mô tả nội dung." : "No description yet.") : cleanOverview,
            cast: cast.trimmingCharacters(in: .whitespacesAndNewlines),
            creator: creator.trimmingCharacters(in: .whitespacesAndNewlines),
            type: movieType,
            videoURLString: movieType == .single ? cleanVideo : "",
            localVideoFilename: movieType == .single ? localVideoFilename : "",
            episodes: movieType == .series ? sortedEps : [],
            posterURLString: cleanPoster.isEmpty ? cleanBanner : cleanPoster,
            backdropURLString: cleanBanner.isEmpty ? cleanPoster : cleanBanner,
            localPosterFilename: localPosterFilename,
            localBannerFilename: localBannerFilename,
            trailerURLString: cleanTrailer,
            colorHexes: selectedPreset.hexes,
            isTop10: isTop10,
            isRecentlyAdded: isRecentlyAdded,
            isOnlyOnLyCute: isOnlyOnLyCute,
            hasDolbyVision: true
        )

        if existingMovie == nil {
            store.addMovie(movie)
        } else {
            store.updateMovie(movie)
        }
        dismiss()
    }
}

// MARK: - Form Thêm / Sửa Từng Tập

struct EpisodeEditorView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss

    let episodeId: UUID
    let isNew: Bool
    let onSave: (Episode) -> Void

    @State private var season: Int
    @State private var number: Int
    @State private var title: String
    @State private var duration: String
    @State private var overview: String
    @State private var videoURLString: String
    @State private var localVideoFilename: String
    @State private var thumbnailURLString: String
    @State private var errorMessage: String?

    init(episode: Episode, isNew: Bool, onSave: @escaping (Episode) -> Void) {
        self.episodeId = episode.id
        self.isNew = isNew
        self.onSave = onSave
        _season = State(initialValue: max(1, episode.season))
        _number = State(initialValue: max(1, episode.number))
        _title = State(initialValue: episode.title)
        _duration = State(initialValue: episode.duration)
        _overview = State(initialValue: episode.overview)
        _videoURLString = State(initialValue: episode.videoURLString)
        _localVideoFilename = State(initialValue: episode.localVideoFilename)
        _thumbnailURLString = State(initialValue: episode.thumbnailURLString)
    }

    var body: some View {
        let l10n = store.l10n
        let isVi = store.language == .vi
        NavigationStack {
            Form {
                Section(isVi ? "Thông tin tập" : "Episode Info") {
                    Stepper(isVi ? "Phần (Mùa): \(season)" : "Season: \(season)", value: $season, in: 1...50)
                    Stepper(isVi ? "Tập số: \(number)" : "Episode #: \(number)", value: $number, in: 1...999)
                    TextField(isVi ? "Tên tập *" : "Episode Title *", text: $title)
                    TextField(isVi ? "Thời lượng" : "Duration", text: $duration)
                }

                Section(isVi ? "Nguồn Video tập này" : "Episode Video Source") {
                    VideoUploadSectionView(
                        localVideoFilename: $localVideoFilename,
                        videoURLString: $videoURLString
                    ) { mins in
                        duration = "\(mins)p"
                    }
                }

                Section(isVi ? "Nội dung & Ảnh tập (tùy chọn)" : "Synopsis & Thumbnail") {
                    TextEditor(text: $overview)
                        .frame(minHeight: 72)
                    TextField(isVi ? "Link ảnh thu nhỏ (tùy chọn)" : "Thumbnail URL (optional)", text: $thumbnailURLString)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                }

                if let err = errorMessage {
                    Section {
                        Text(err).foregroundColor(.lcRed)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.black.ignoresSafeArea())
            .navigationTitle(isNew ? l10n.addEpisode : "\(l10n.editEpisode) P\(season):T\(number)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(l10n.cancel) { dismiss() }
                        .foregroundColor(.white)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(l10n.save) {
                        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
                        let cleanURL = videoURLString.trimmingCharacters(in: .whitespacesAndNewlines)
                        let hasLocal = LocalVideoStore.existingFileURL(filename: localVideoFilename) != nil
                        guard !cleanTitle.isEmpty else {
                            errorMessage = isVi ? "Vui lòng nhập tên tập." : "Please enter episode title."
                            return
                        }
                        guard hasLocal || (!cleanURL.isEmpty && URL(string: cleanURL) != nil) else {
                            errorMessage = isVi
                                ? "Vui lòng dán link video hợp lệ hoặc chọn từ máy."
                                : "Please paste a valid URL or upload from device."
                            return
                        }
                        let mins = Int(duration.filter(\.isNumber)) ?? 45
                        let saved = Episode(
                            id: episodeId,
                            season: season,
                            number: number,
                            title: cleanTitle,
                            duration: duration.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "45p" : duration.trimmingCharacters(in: .whitespacesAndNewlines),
                            durationMinutes: max(1, mins),
                            overview: overview.trimmingCharacters(in: .whitespacesAndNewlines),
                            videoURLString: cleanURL,
                            localVideoFilename: localVideoFilename,
                            thumbnailURLString: thumbnailURLString.trimmingCharacters(in: .whitespacesAndNewlines)
                        )
                        onSave(saved)
                        dismiss()
                    }
                    .bold()
                    .foregroundColor(.lcRed)
                }
            }
        }
    }
}
