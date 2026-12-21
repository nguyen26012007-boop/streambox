import SwiftUI

/// Trang chi tiết phim chuẩn Netflix iOS 100%:
/// Nền đen thuần #000000, Video preview 16:9 tràn viền, nút Phát (trắng) & Tải xuống (#2B2B2B) dạng chữ nhật bo 4.5pt,
/// Mô tả trực tiếp không khung kính, 4 nút tương tác, tab vạch đỏ trên cùng, danh sách tập sạch chuẩn Netflix.
struct DetailView: View {
    enum DetailTab: Hashable {
        case episodes
        case similar
        case trailers
    }

    let movieId: UUID

    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss

    @State private var selectedTab: DetailTab = .episodes
    @State private var selectedSeason: Int = 1
    @State private var isMuted: Bool = true
    @State private var showEditor = false
    @State private var showSeasonInfo = false
    @State private var activePlayback: PlaybackRequest?
    @State private var activeYouTubeTrailer: TrailerPlaybackRequest?

    private var movie: Movie? {
        store.movie(by: movieId)
    }

    var body: some View {
        let l10n = store.l10n
        Group {
            if let movie {
                detailBody(for: movie, l10n: l10n)
                    .onAppear {
                        selectedSeason = movie.seasons.first ?? 1
                        if movie.type == .single {
                            selectedTab = .similar
                        }
                    }
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "film")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    Text(l10n.movieDeleted)
                        .foregroundColor(.secondary)
                    Button(l10n.close) { dismiss() }
                        .foregroundColor(.lcRed)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.black.ignoresSafeArea())
            }
        }
        .sheet(isPresented: $showEditor) {
            if let movie {
                MovieEditorView(existingMovie: movie)
            }
        }
        .background(
            Color.clear
                .fullScreenCover(item: $activeYouTubeTrailer) { req in
                    YouTubeTrailerSheetView(request: req)
                }
        )
        .fullScreenCover(item: $activePlayback) { req in
            PlayerView(initialRequest: req)
        }
    }

    private func onPlayRequest(_ req: PlaybackRequest) {
        OrientationManager.enterLandscapePlayer()
        activePlayback = req
    }

    private func playTrailer(for movie: Movie) {
        store.markTrailerWatched(movie)
        guard let req = store.trailerRequest(for: movie) else {
            if let fallback = store.resumeRequest(for: movie) {
                OrientationManager.enterLandscapePlayer()
                activePlayback = fallback
            }
            return
        }
        OrientationManager.enterLandscapePlayer()
        if req.youtubeVideoID != nil {
            activeYouTubeTrailer = req
        } else if let directURL = req.directStreamURL {
            activePlayback = PlaybackRequest(
                movieId: movie.id,
                movieTitle: "\(movie.title) • Trailer",
                episode: nil,
                streamURL: directURL,
                totalDurationMinutes: 3
            )
        }
    }

    private func detailBody(for movie: Movie, l10n: L10n) -> some View {
        let resumeReq = store.resumeRequest(for: movie)
        let activeEpisode = resumeReq?.episode
        let watchedFraction = store.progressFraction(for: movie, episode: activeEpisode)
        let watchedSec = store.progress(for: movie, episode: activeEpisode)
        let totalMin = activeEpisode?.durationMinutes ?? movie.durationMinutes
        let remainingMin = max(1, totalMin - Int(watchedSec / 60))
        let isDownloaded = store.isDownloaded(movie)
        let userRating = store.rating(for: movie)

        return ZStack(alignment: .top) {
            Color.black.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    previewHeader(for: movie, progress: max(0.06, watchedFraction), onPlay: {
                        if movie.hasTrailer {
                            playTrailer(for: movie)
                        } else if let req = resumeReq {
                            onPlayRequest(req)
                        }
                    })

                    VStack(alignment: .leading, spacing: 11) {
                        // Brand mark: N SERIES / N FILM
                        HStack(spacing: 6) {
                            NetflixRibbonMark(size: 15)
                            Text(movie.type == .series ? "SERIES" : "FILM")
                                .font(.lcBold(10.5))
                                .tracking(2.8)
                                .foregroundColor(Color(hex: "B3B3B3"))
                            Spacer()
                            if store.isAdmin {
                                Button {
                                    showEditor = true
                                } label: {
                                    Label(l10n.editMovie, systemImage: "pencil")
                                        .font(.lcSemiBold(11.5))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background(Color(hex: "2B2B2B"))
                                        .foregroundColor(.white)
                                        .cornerRadius(4)
                                }
                            }
                        }

                        Text(movie.title)
                            .font(.lcBold(22))
                            .tracking(-0.3)
                            .foregroundColor(.white)

                        // Metadata row: 2025 [T18] 5 phần Dolby VISION [HD]
                        HStack(spacing: 8) {
                            Text(String(movie.year))
                                .font(.lcRegular(13))
                                .foregroundColor(Color(hex: "B3B3B3"))

                            Text(movie.rating)
                                .font(.lcBold(10.5))
                                .foregroundColor(.white)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(Color(hex: "333333"))
                                .cornerRadius(2.5)

                            Text(movie.infoSummary(l10n))
                                .font(.lcRegular(13))
                                .foregroundColor(Color(hex: "B3B3B3"))

                            if movie.hasDolbyVision {
                                HStack(spacing: 2) {
                                    Image(systemName: "d.square.fill")
                                        .font(.system(size: 10))
                                    Text("VISION")
                                        .font(.system(size: 9, weight: .heavy))
                                }
                                .foregroundColor(Color(hex: "B3B3B3"))
                            }

                            Text("HD")
                                .font(.system(size: 9.5, weight: .bold))
                                .foregroundColor(Color(hex: "D4D4D4"))
                                .padding(.horizontal, 4)
                                .padding(.vertical, 1)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 2)
                                        .stroke(Color(hex: "737373"), lineWidth: 1)
                                )
                        }

                        if !movie.tagline.isEmpty {
                            Text(movie.tagline)
                                .font(.lcSemiBold(14.5))
                                .foregroundColor(.white)
                        }

                        // 2 nút chính dạng chữ nhật bo 4.5pt chuẩn Netflix iOS
                        VStack(spacing: 8) {
                            let canPlay = resumeReq != nil || movie.youtubeTrailerID != nil
                            Button {
                                if let req = resumeReq {
                                    onPlayRequest(req)
                                } else if movie.youtubeTrailerID != nil {
                                    playTrailer(for: movie)
                                }
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "play.fill")
                                        .font(.system(size: 15))
                                    Text(watchedSec > 1 ? l10n.resumeWatch : l10n.play)
                                        .font(.lcSemiBold(15.5))
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 44)
                                .background(canPlay ? Color.white : Color(hex: "555555"))
                                .foregroundColor(.black)
                                .clipShape(RoundedRectangle(cornerRadius: 4.5, style: .continuous))
                            }
                            .buttonStyle(LiquidGlassPressStyle())
                            .disabled(!canPlay)

                            Button {
                                store.toggleDownload(movie)
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: isDownloaded ? "checkmark" : "arrow.down.to.line")
                                        .font(.system(size: 15, weight: .semibold))
                                    Text(downloadButtonTitle(movie: movie, activeEpisode: activeEpisode, isDownloaded: isDownloaded, l10n: l10n))
                                        .font(.lcSemiBold(15.5))
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 44)
                                .background(Color(hex: "2B2B2B"))
                                .foregroundColor(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 4.5, style: .continuous))
                            }
                            .buttonStyle(LiquidGlassPressStyle())
                        }
                        .padding(.top, 2)

                        // Thanh tiến độ tập hiện tại
                        if let ep = activeEpisode {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("\(ep.shortCode) \(ep.title)")
                                    .font(.lcBold(14))
                                    .foregroundColor(.white)

                                HStack(spacing: 10) {
                                    GeometryReader { geo in
                                        ZStack(alignment: .leading) {
                                            Rectangle().fill(Color(hex: "4D4D4D"))
                                            Rectangle()
                                                .fill(Color.lcRed)
                                                .frame(width: geo.size.width * max(0.05, watchedFraction))
                                        }
                                    }
                                    .frame(height: 3)

                                    Text(l10n.timeLeftMinutes(remainingMin))
                                        .font(.lcRegular(12))
                                        .foregroundColor(Color(hex: "A3A3A3"))
                                }
                            }
                            .padding(.top, 4)
                        }

                        // Mô tả nội dung trực tiếp trên nền đen chuẩn Netflix (không bọc khung kính)
                        Text(movie.overview)
                            .font(.lcRegular(13.5))
                            .lineSpacing(3)
                            .foregroundColor(.white.opacity(0.92))
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 2)

                        if !movie.cast.isEmpty || !movie.creator.isEmpty {
                            VStack(alignment: .leading, spacing: 3) {
                                if !movie.cast.isEmpty {
                                    Text("\(l10n.castLabel): \(movie.cast)")
                                        .font(.lcRegular(12))
                                        .foregroundColor(Color.lcMuted)
                                        .lineLimit(2)
                                }
                                if !movie.creator.isEmpty {
                                    Text("\(l10n.creatorLabel): \(movie.creator)")
                                        .font(.lcRegular(12))
                                        .foregroundColor(Color.lcMuted)
                                        .lineLimit(1)
                                }
                            }
                        }

                        // Thanh 4 nút tương tác căn trái chuẩn Netflix
                        HStack(alignment: .top, spacing: 0) {
                            actionIconButton(
                                icon: store.isInList(movie) ? "checkmark" : "plus",
                                title: l10n.myList
                            ) {
                                store.toggleList(movie)
                            }

                            Menu {
                                Button {
                                    store.setRating(.dislike, for: movie)
                                } label: {
                                    Label(l10n.ratingNotForMe, systemImage: "hand.thumbsdown")
                                }
                                Button {
                                    store.setRating(.like, for: movie)
                                } label: {
                                    Label(l10n.ratingLike, systemImage: "hand.thumbsup")
                                }
                                Button {
                                    store.setRating(.love, for: movie)
                                } label: {
                                    Label(l10n.ratingLove, systemImage: "heart.fill")
                                }
                            } label: {
                                VStack(spacing: 6) {
                                    Image(systemName: ratingIconName(userRating))
                                        .font(.system(size: 21))
                                        .foregroundColor(userRating == nil ? .white : .lcRed)
                                    Text(l10n.rate)
                                        .font(.lcRegular(11))
                                        .foregroundColor(Color(hex: "A3A3A3"))
                                }
                                .frame(maxWidth: .infinity)
                            }

                            ShareLink(item: "\(movie.title) — LyCute") {
                                VStack(spacing: 6) {
                                    Image(systemName: "paperplane")
                                        .font(.system(size: 20))
                                        .foregroundColor(.white)
                                    Text(l10n.share)
                                        .font(.lcRegular(11))
                                        .foregroundColor(Color(hex: "A3A3A3"))
                                }
                                .frame(maxWidth: .infinity)
                            }

                            if movie.type == .series {
                                actionIconButton(
                                    icon: isDownloaded ? "checkmark.circle" : "arrow.down.to.line",
                                    title: l10n.downloadSeason(selectedSeason)
                                ) {
                                    store.toggleDownload(movie)
                                }
                            } else if store.isAdmin {
                                actionIconButton(icon: "pencil", title: l10n.editMovie) {
                                    showEditor = true
                                }
                            }
                        }
                        .padding(.top, 10)
                    }
                    .padding(.horizontal, 14)
                    .padding(.top, 12)

                    // Thanh Tab dưới (vạch đỏ ở TRÊN chuẩn Netflix)
                    tabHeaderRow(for: movie, l10n: l10n)
                        .padding(.top, 16)

                    Group {
                        if selectedTab == .episodes && movie.type == .series {
                            episodesTabContent(for: movie, l10n: l10n)
                        } else if selectedTab == .similar {
                            similarTabContent(for: movie)
                        } else {
                            trailersTabContent(for: movie, l10n: l10n)
                        }
                    }
                    .padding(.top, 14)
                    .padding(.bottom, 40)
                }
            }
        }
        .alert(movie.title, isPresented: $showSeasonInfo) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("\(movie.infoSummary(l10n)) • \(movie.rating) • \(movie.genre)")
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 24, coordinateSpace: .local)
                .onEnded { value in
                    let dx = value.translation.width
                    let dy = abs(value.translation.height)
                    if value.startLocation.x < 70 && dx > 85 && dx > dy * 1.4 {
                        dismiss()
                    }
                }
        )
    }

    // MARK: - Preview Header 16:9

    private func previewHeader(for movie: Movie, progress: Double, onPlay: @escaping () -> Void) -> some View {
        ZStack {
            LinearGradient(colors: movie.colors, startPoint: .topLeading, endPoint: .bottomTrailing)

            SmartArtworkImage(
                localFilename: movie.effectiveBannerLocalFile,
                remoteURL: movie.backdropURL
            )

            LinearGradient(colors: [.black.opacity(0.25), .clear, .black.opacity(0.55)], startPoint: .top, endPoint: .bottom)

            VStack {
                HStack(spacing: 10) {
                    Spacer()
                    Button {} label: {
                        Image(systemName: "airplayvideo")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 32, height: 32)
                            .background(Color.black.opacity(0.68))
                            .clipShape(Circle())
                    }
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 36, height: 36)
                            .background(Color.black.opacity(0.68))
                            .clipShape(Circle())
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 12)
                .padding(.top, 10)

                Spacer()

                HStack(alignment: .bottom) {
                    if movie.hasTrailer {
                        Button {
                            playTrailer(for: movie)
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "play.fill")
                                    .font(.system(size: 11))
                                    .foregroundColor(.white)
                                Text(store.l10n.watchTrailer)
                                    .font(.lcSemiBold(12))
                                    .foregroundColor(.white)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.black.opacity(0.72))
                            .cornerRadius(4)
                        }
                        .buttonStyle(.plain)
                    }
                    Spacer()
                    Button {
                        isMuted.toggle()
                    } label: {
                        Image(systemName: isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.white)
                            .frame(width: 30, height: 30)
                            .background(Color.black.opacity(0.72))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 8)

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Rectangle().fill(Color.white.opacity(0.24))
                        Rectangle()
                            .fill(Color.lcRed)
                            .frame(width: geo.size.width * progress)
                    }
                }
                .frame(height: 2.5)
            }
        }
        .frame(height: 222)
        .frame(maxWidth: .infinity)
        .clipped()
        .onTapGesture(perform: onPlay)
    }

    // MARK: - Tabs & Episodes (Netflix Flat Black Layout)

    private func tabHeaderRow(for movie: Movie, l10n: L10n) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 22) {
                if movie.type == .series {
                    detailTabButton(title: l10n.tabEpisodes, tab: .episodes)
                }
                detailTabButton(title: l10n.tabSimilar, tab: .similar)
                detailTabButton(title: l10n.tabTrailers, tab: .trailers)
            }
            .padding(.horizontal, 14)
        }
        .overlay(alignment: .top) {
            Rectangle().fill(Color(hex: "262626")).frame(height: 1)
        }
    }

    private func detailTabButton(title: String, tab: DetailTab) -> some View {
        let isSelected = selectedTab == tab
        return Button {
            withAnimation(.easeInOut(duration: 0.16)) {
                selectedTab = tab
            }
        } label: {
            VStack(spacing: 10) {
                Rectangle()
                    .fill(isSelected ? Color.lcRed : Color.clear)
                    .frame(height: 4)
                Text(title)
                    .font(isSelected ? .lcBold(14.5) : .lcMedium(14.5))
                    .foregroundColor(isSelected ? .white : Color.lcMuted)
            }
        }
        .buttonStyle(.plain)
    }

    private func episodesTabContent(for movie: Movie, l10n: L10n) -> some View {
        let seasonEps = movie.episodes(inSeason: selectedSeason)
        return VStack(alignment: .leading, spacing: 18) {
            HStack {
                Menu {
                    ForEach(movie.seasons, id: \.self) { season in
                        Button(l10n.seasonLabel(season)) {
                            selectedSeason = season
                        }
                    }
                } label: {
                    HStack(spacing: 8) {
                        Text(l10n.seasonLabel(selectedSeason))
                            .font(.lcSemiBold(14.5))
                        Image(systemName: "chevron.down")
                            .font(.system(size: 11, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Color(hex: "262626"))
                    .cornerRadius(4.5)
                }

                Spacer()

                Button {
                    showSeasonInfo = true
                } label: {
                    Image(systemName: "info.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                }
            }
            .padding(.horizontal, 14)

            // Danh sách từng tập phẳng trực tiếp trên nền đen chuẩn Netflix
            VStack(spacing: 20) {
                ForEach(seasonEps) { ep in
                    let epFraction = store.progressFraction(for: movie, episode: ep)
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 12) {
                            Button {
                                if let url = ep.videoURL {
                                    onPlayRequest(PlaybackRequest(
                                        movieId: movie.id,
                                        movieTitle: movie.title,
                                        episode: ep,
                                        streamURL: url,
                                        totalDurationMinutes: ep.durationMinutes
                                    ))
                                }
                            } label: {
                                LandscapeThumbView(
                                    movie: movie,
                                    imageURL: ep.thumbnailURL,
                                    width: 130,
                                    height: 74,
                                    showPlayCenter: true,
                                    progress: epFraction > 0.01 ? epFraction : nil
                                )
                            }
                            .buttonStyle(.plain)

                            VStack(alignment: .leading, spacing: 3) {
                                Text("\(ep.number). \(ep.title)")
                                    .font(.lcSemiBold(14.5))
                                    .foregroundColor(.white)
                                    .lineLimit(2)
                                Text(ep.duration)
                                    .font(.lcRegular(12))
                                    .foregroundColor(Color.lcMuted)
                            }

                            Spacer()

                            Button {
                                store.toggleDownload(movie)
                            } label: {
                                Image(systemName: "arrow.down.to.line")
                                    .font(.system(size: 18))
                                    .foregroundColor(.white)
                                    .padding(6)
                            }
                            .buttonStyle(.plain)
                        }

                        if !ep.overview.isEmpty {
                            Text(ep.overview)
                                .font(.lcRegular(12.5))
                                .lineSpacing(2)
                                .foregroundColor(Color(hex: "9E9E9E"))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(.horizontal, 14)
                }
            }
        }
    }

    private func similarTabContent(for movie: Movie) -> some View {
        let others = store.movies.filter { $0.id != movie.id }
        let columns = [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)]
        return LazyVGrid(columns: columns, spacing: 8) {
            ForEach(others) { other in
                Button {
                    if let req = store.resumeRequest(for: other) {
                        onPlayRequest(req)
                    }
                } label: {
                    PosterView(movie: other, width: 112, heightRatio: 1.46, cornerRadius: 4)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
    }

    private func trailersTabContent(for movie: Movie, l10n: L10n) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            if movie.hasTrailer {
                Button {
                    playTrailer(for: movie)
                } label: {
                    VStack(alignment: .leading, spacing: 8) {
                        ZStack(alignment: .topLeading) {
                            LandscapeThumbView(
                                movie: movie,
                                imageURL: movie.youtubeThumbnailURL,
                                width: UIScreen.main.bounds.width - 28,
                                height: 196,
                                showPlayCenter: true
                            )
                            if movie.youtubeTrailerID != nil {
                                Label(l10n.youtubeTrailer, systemImage: "play.rectangle.fill")
                                    .font(.lcBold(10))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3.5)
                                    .background(Color.lcRed)
                                    .cornerRadius(3)
                                    .padding(10)
                            }
                        }
                        Text("\(l10n.watchTrailer): \(movie.title)")
                            .font(.lcSemiBold(14.5))
                            .foregroundColor(.white)
                        if !movie.tagline.isEmpty {
                            Text(movie.tagline)
                                .font(.lcRegular(12.5))
                                .foregroundColor(Color.lcMuted)
                        }
                    }
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 14)
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    Text(l10n.noTrailerYet)
                        .font(.lcRegular(14))
                        .foregroundColor(Color.lcMuted)
                    if store.isAdmin {
                        Button {
                            showEditor = true
                        } label: {
                            Label(l10n.editMovie, systemImage: "plus.circle.fill")
                                .font(.lcSemiBold(13))
                                .foregroundColor(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(Color.lcRed)
                                .cornerRadius(4.5)
                        }
                    }
                }
                .padding(.horizontal, 14)
            }
        }
    }

    private func actionIconButton(icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 21))
                    .foregroundColor(.white)
                Text(title)
                    .font(.lcRegular(11))
                    .foregroundColor(Color(hex: "A3A3A3"))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }

    private func downloadButtonTitle(movie: Movie, activeEpisode: Episode?, isDownloaded: Bool, l10n: L10n) -> String {
        if isDownloaded { return l10n.downloaded }
        if let ep = activeEpisode { return "\(l10n.download) \(ep.shortCode)" }
        return l10n.download
    }

    private func ratingIconName(_ rating: UserRating?) -> String {
        switch rating {
        case .dislike: return "hand.thumbsdown.fill"
        case .like: return "hand.thumbsup.fill"
        case .love: return "heart.fill"
        case nil: return "hand.thumbsup"
        }
    }
}
