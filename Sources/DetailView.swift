import SwiftUI

/// Trang chi tiết phim — thiết kế giống hệt ảnh #1 & #3:
/// Video preview header, nút Tiếp tục xem / Tải xuống, thanh tiến độ tập, 4 nút tương tác, tab Các tập / Tương tự / Trailer & danh sách Phần/Tập.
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
                .background(Color.lcBackground.ignoresSafeArea())
            }
        }
        .sheet(isPresented: $showEditor) {
            if let movie {
                MovieEditorView(existingMovie: movie)
            }
        }
        .fullScreenCover(item: $activePlayback) { req in
            PlayerView(initialRequest: req)
        }
    }

    private func onPlayRequest(_ req: PlaybackRequest) {
        activePlayback = req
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
            Color.lcBackground.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // Top Preview Backdrop (Ảnh #1 & #3)
                    previewHeader(for: movie, progress: max(0.06, watchedFraction), onPlay: {
                        if let req = resumeReq { onPlayRequest(req) }
                    })

                    VStack(alignment: .leading, spacing: 14) {
                        // Brand mark + Title
                        HStack(spacing: 6) {
                            Text("LYCUTE")
                                .font(.system(size: 13, weight: .black))
                                .tracking(1.5)
                                .foregroundColor(.lcRed)
                            Spacer()
                            if store.isAdmin {
                                Button {
                                    showEditor = true
                                } label: {
                                    Label(l10n.editMovie, systemImage: "pencil")
                                        .font(.caption.bold())
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background(Color.white.opacity(0.14))
                                        .foregroundColor(.white)
                                        .clipShape(Capsule())
                                }
                            }
                        }

                        Text(movie.title)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)

                        // Metadata badges: 2021 [T18] 5 phần Dolby VISION [HD]
                        HStack(spacing: 8) {
                            Text(String(movie.year))
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.85))

                            Text(movie.rating)
                                .font(.caption2.bold())
                                .foregroundColor(.white)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(Color.white.opacity(0.22))
                                .cornerRadius(3)

                            Text(movie.infoSummary(l10n))
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.85))

                            if movie.hasDolbyVision {
                                HStack(spacing: 2) {
                                    Image(systemName: "d.square.fill")
                                        .font(.caption2)
                                    Text("Dolby VISION")
                                        .font(.system(size: 9, weight: .bold))
                                }
                                .foregroundColor(.white.opacity(0.85))
                            }

                            Text("HD")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.white.opacity(0.9))
                                .padding(.horizontal, 4)
                                .padding(.vertical, 1)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 2)
                                        .stroke(Color.white.opacity(0.55), lineWidth: 1)
                                )
                        }

                        if !movie.tagline.isEmpty {
                            Text(movie.tagline)
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(.white)
                        }

                        // 2 nút chính dạng Pill giống hệt ảnh #3
                        VStack(spacing: 10) {
                            Button {
                                if let req = resumeReq {
                                    onPlayRequest(req)
                                }
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "play.fill")
                                        .font(.system(size: 15))
                                    Text(watchedSec > 1 ? l10n.resumeWatch : l10n.play)
                                        .font(.system(size: 16, weight: .bold))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13)
                                .background(resumeReq == nil ? Color.gray : Color.white)
                                .foregroundColor(.black)
                                .clipShape(Capsule())
                            }
                            .disabled(resumeReq == nil)

                            Button {
                                store.toggleDownload(movie)
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: isDownloaded ? "checkmark" : "arrow.down.to.line")
                                        .font(.system(size: 15, weight: .semibold))
                                    Text(downloadButtonTitle(movie: movie, activeEpisode: activeEpisode, isDownloaded: isDownloaded, l10n: l10n))
                                        .font(.system(size: 16, weight: .bold))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13)
                                .foregroundColor(.white)
                                .liquidGlassCapsule(tint: .white, tintOpacity: 0.10, darkBackdrop: 0.42, shadowRadius: 8)
                            }
                            .buttonStyle(LiquidGlassPressStyle())
                        }

                        // Thanh tiến độ tập hiện tại (ảnh #3: P3:T6 Mọi thứ đều lu mờ + thanh đỏ + còn 34p)
                        if let ep = activeEpisode {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("\(ep.shortCode) \(ep.title)")
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundColor(.white)

                                HStack(spacing: 10) {
                                    GeometryReader { geo in
                                        ZStack(alignment: .leading) {
                                            Capsule().fill(Color.white.opacity(0.25))
                                            Capsule()
                                                .fill(Color.lcRed)
                                                .frame(width: geo.size.width * max(0.05, watchedFraction))
                                        }
                                    }
                                    .frame(height: 3.5)

                                    Text(l10n.timeLeftMinutes(remainingMin))
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.75))
                                }
                            }
                            .padding(.top, 4)
                        }

                        // Mô tả nội dung + Diễn viên + Tác giả
                        Text(movie.overview)
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.92))
                            .fixedSize(horizontal: false, vertical: true)

                        VStack(alignment: .leading, spacing: 3) {
                            if !movie.cast.isEmpty {
                                Text("\(l10n.castLabel): \(movie.cast)")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.58))
                            }
                            if !movie.creator.isEmpty {
                                Text("\(l10n.creatorLabel): \(movie.creator)")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.58))
                            }
                        }

                        // Thanh 4 nút tương tác (Danh sách | Xếp hạng | Chia sẻ | Tải mùa)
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
                                        .font(.system(size: 22))
                                        .foregroundColor(userRating == nil ? .white : .lcRed)
                                    Text(l10n.rate)
                                        .font(.caption2)
                                        .foregroundColor(.white.opacity(0.75))
                                }
                                .frame(maxWidth: .infinity)
                            }

                            ShareLink(item: "\(movie.title) — LyCute") {
                                VStack(spacing: 6) {
                                    Image(systemName: "paperplane")
                                        .font(.system(size: 21))
                                        .foregroundColor(.white)
                                    Text(l10n.share)
                                        .font(.caption2)
                                        .foregroundColor(.white.opacity(0.75))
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
                        .padding(.top, 6)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 14)

                    // Thanh Tab dưới (vạch đỏ ở TRÊN giống hệt ảnh #3!)
                    tabHeaderRow(for: movie, l10n: l10n)
                        .padding(.top, 18)

                    // Nội dung từng tab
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
    }

    // MARK: - Preview Header (Ảnh #1 & #3)

    private func previewHeader(for movie: Movie, progress: Double, onPlay: @escaping () -> Void) -> some View {
        ZStack {
            LinearGradient(colors: movie.colors, startPoint: .topLeading, endPoint: .bottomTrailing)

            if let url = movie.backdropURL {
                AsyncImage(url: url) { phase in
                    if case .success(let image) = phase {
                        image.resizable().scaledToFill()
                    }
                }
            }

            LinearGradient(colors: [.black.opacity(0.25), .clear, .black.opacity(0.65)], startPoint: .top, endPoint: .bottom)

            // Top-right Cast + Close buttons
            VStack {
                HStack {
                    Spacer()
                    Button {} label: {
                        Image(systemName: "airplayvideo")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .liquidGlassCircle(size: 38, tint: .white, tintOpacity: 0.12, darkBackdrop: 0.36)
                    }
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .liquidGlassCircle(size: 38, tint: .white, tintOpacity: 0.12, darkBackdrop: 0.36)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.top, 12)

                Spacer()

                // Bottom caption + Mute toggle + thin red progress line
                HStack(alignment: .bottom) {
                    Spacer()
                    Button {
                        isMuted.toggle()
                    } label: {
                        Image(systemName: isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                            .font(.system(size: 13))
                            .foregroundColor(.white)
                            .liquidGlassCircle(size: 32, tint: .white, tintOpacity: 0.12, darkBackdrop: 0.42)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 8)

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Rectangle().fill(Color.white.opacity(0.22))
                        Rectangle()
                            .fill(Color.lcRed)
                            .frame(width: geo.size.width * progress)
                    }
                }
                .frame(height: 2.5)
            }
        }
        .frame(height: 225)
        .frame(maxWidth: .infinity)
        .clipped()
        .onTapGesture(perform: onPlay)
    }

    // MARK: - Tabs & Episodes (Ảnh #1 & #3)

    private func tabHeaderRow(for movie: Movie, l10n: L10n) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 22) {
                if movie.type == .series {
                    detailTabButton(title: l10n.tabEpisodes, tab: .episodes)
                }
                detailTabButton(title: l10n.tabSimilar, tab: .similar)
                detailTabButton(title: l10n.tabTrailers, tab: .trailers)
            }
            .padding(.horizontal, 16)
        }
        .overlay(alignment: .top) {
            Rectangle().fill(Color.white.opacity(0.14)).frame(height: 0.6)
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
                    .frame(height: 3.5)
                Text(title)
                    .font(.system(size: 15, weight: isSelected ? .bold : .medium))
                    .foregroundColor(isSelected ? .white : .white.opacity(0.55))
            }
        }
        .buttonStyle(.plain)
    }

    private func episodesTabContent(for movie: Movie, l10n: L10n) -> some View {
        let seasonEps = movie.episodes(inSeason: selectedSeason)
        return VStack(alignment: .leading, spacing: 14) {
            // Season dropdown pill + Info (i) icon (Ảnh #1)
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
                            .font(.system(size: 15, weight: .semibold))
                        Image(systemName: "chevron.down")
                            .font(.system(size: 12, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .liquidGlassCapsule(tint: .white, tintOpacity: 0.08, darkBackdrop: 0.42, shadowRadius: 6)
                }

                Spacer()

                Button {
                    showSeasonInfo = true
                } label: {
                    Image(systemName: "info.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.white)
                }
            }
            .padding(.horizontal, 16)

            // Danh sách từng tập (Ảnh #1)
            VStack(spacing: 18) {
                ForEach(seasonEps) { ep in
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
                                    width: 132,
                                    height: 74,
                                    showPlayCenter: true
                                )
                            }
                            .buttonStyle(.plain)

                            VStack(alignment: .leading, spacing: 4) {
                                Text("\(ep.number). \(ep.title)")
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundColor(.white)
                                    .lineLimit(2)
                                Text(ep.duration)
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.6))
                            }

                            Spacer()

                            Button {
                                store.toggleDownload(movie)
                            } label: {
                                Image(systemName: "arrow.down.to.line")
                                    .font(.system(size: 18))
                                    .foregroundColor(.white)
                            }
                            .buttonStyle(.plain)
                        }

                        if !ep.overview.isEmpty {
                            Text(ep.overview)
                                .font(.system(size: 13))
                                .foregroundColor(.white.opacity(0.75))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
        }
    }

    private func similarTabContent(for movie: Movie) -> some View {
        let others = store.movies.filter { $0.id != movie.id }
        let columns = [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)]
        return LazyVGrid(columns: columns, spacing: 10) {
            ForEach(others) { other in
                Button {
                    if let req = store.resumeRequest(for: other) {
                        onPlayRequest(req)
                    }
                } label: {
                    PosterView(movie: other, width: 112, heightRatio: 1.48)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
    }

    private func trailersTabContent(for movie: Movie, l10n: L10n) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Button {
                store.markTrailerWatched(movie)
                if let req = store.resumeRequest(for: movie) {
                    onPlayRequest(req)
                }
            } label: {
                VStack(alignment: .leading, spacing: 8) {
                    LandscapeThumbView(movie: movie, width: UIScreen.main.bounds.width - 32, height: 190, showPlayCenter: true)
                    Text("Trailer: \(movie.title)")
                        .font(.subheadline.bold())
                        .foregroundColor(.white)
                    if !movie.tagline.isEmpty {
                        Text(movie.tagline)
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.68))
                    }
                }
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 16)
        }
    }

    private func actionIconButton(icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(.white)
                Text(title)
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.75))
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
