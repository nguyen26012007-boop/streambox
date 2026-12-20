import SwiftUI

/// Tab Clip / Mới & Hot — chuẩn 100% giao diện "Mới & Hot" của Netflix iOS:
/// Nền đen thuần #000000, thanh chip lọc trắng/tối, thẻ preview 16:9 + tiêu đề + nút Danh sách & Thông tin + mô tả + tag.
struct ClipsView: View {
    enum FeedFilter: Int, CaseIterable {
        case everyoneWatching
        case top10
        case comingSoon
    }

    @EnvironmentObject var store: Store
    let onSelectMovie: (Movie) -> Void
    let onPlayMovie: (Movie) -> Void
    let onPlayTrailer: (Movie) -> Void

    @State private var selectedFeed: FeedFilter = .everyoneWatching

    private var feedMovies: [Movie] {
        switch selectedFeed {
        case .everyoneWatching:
            return store.movies
        case .top10:
            let top = store.movies.filter(\.isTop10)
            return top.isEmpty ? store.movies : top
        case .comingSoon:
            let recent = store.movies.filter(\.isRecentlyAdded)
            return recent.isEmpty ? store.movies : recent
        }
    }

    var body: some View {
        let l10n = store.l10n
        ZStack {
            Color.black.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                LazyVStack(alignment: .leading, spacing: 26) {
                    // Header chuẩn Netflix New & Hot
                    HStack {
                        Text(l10n.clips)
                            .font(.lcBold(22))
                            .tracking(-0.3)
                            .foregroundColor(.white)
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                    // Thanh pill lọc chuẩn Netflix New & Hot
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            feedChip(
                                emoji: "🔥",
                                title: store.language == .vi ? "Mọi người đang xem" : "Everyone's Watching",
                                active: selectedFeed == .everyoneWatching
                            ) {
                                selectedFeed = .everyoneWatching
                            }
                            feedChip(
                                emoji: "🏆",
                                title: "Top 10",
                                active: selectedFeed == .top10
                            ) {
                                selectedFeed = .top10
                            }
                            feedChip(
                                emoji: "🍿",
                                title: store.language == .vi ? "Mới thêm" : "Coming Soon",
                                active: selectedFeed == .comingSoon
                            ) {
                                selectedFeed = .comingSoon
                            }
                        }
                        .padding(.horizontal, 16)
                    }

                    ForEach(feedMovies) { movie in
                        netflixFeedCard(movie, l10n: l10n)
                    }
                }
                .padding(.bottom, 96)
            }
        }
    }

    private func feedChip(emoji: String, title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Text(emoji).font(.system(size: 13))
                Text(title)
                    .font(.lcBold(13))
            }
            .foregroundColor(active ? .black : .white)
            .padding(.horizontal, 14)
            .padding(.vertical, 7.5)
            .background(active ? Color.white : Color(hex: "1A1A1A"))
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func netflixFeedCard(_ movie: Movie, l10n: L10n) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // 16:9 Trailer / Backdrop Preview
            Button {
                store.markTrailerWatched(movie)
                if movie.hasTrailer {
                    onPlayTrailer(movie)
                } else {
                    onPlayMovie(movie)
                }
            } label: {
                ZStack {
                    LinearGradient(colors: movie.colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                    SmartArtworkImage(
                        localFilename: movie.effectiveBannerLocalFile,
                        remoteURL: movie.backdropURL
                    )
                    LinearGradient(colors: [.black.opacity(0.08), .clear, .black.opacity(0.45)], startPoint: .top, endPoint: .bottom)

                    ZStack {
                        Circle()
                            .fill(Color.black.opacity(0.55))
                            .frame(width: 54, height: 54)
                        Circle()
                            .stroke(Color.white, lineWidth: 1.8)
                            .frame(width: 54, height: 54)
                        Image(systemName: "play.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                            .offset(x: 2)
                    }

                    VStack {
                        HStack {
                            if movie.isOnlyOnLyCute {
                                NetflixRibbonMark(size: 16)
                                    .padding(10)
                            }
                            Spacer()
                            if movie.youtubeTrailerID != nil {
                                Text("TRAILER")
                                    .font(.lcBold(9.5))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 3)
                                    .background(Color.lcRed)
                                    .cornerRadius(3)
                                    .padding(10)
                            }
                        }
                        Spacer()
                        HStack {
                            Spacer()
                            Text(movie.rating)
                                .font(.lcBold(10))
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2.5)
                                .background(Color.black.opacity(0.72))
                                .cornerRadius(3)
                                .padding(10)
                        }
                    }
                }
                .frame(height: 210)
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
            .buttonStyle(.plain)

            // Title + Action Icons (Chia sẻ / Danh sách / Phát)
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 5) {
                        NetflixRibbonMark(size: 13)
                        Text(movie.type == .series ? "SERIES" : "FILM")
                            .font(.lcBold(9.5))
                            .tracking(2.4)
                            .foregroundColor(Color(hex: "B3B3B3"))
                    }
                    Text(movie.title.uppercased())
                        .font(.lcPosterTitle(24))
                        .foregroundColor(.white)
                        .lineLimit(1)
                }

                Spacer()

                HStack(spacing: 18) {
                    Button {
                        store.toggleList(movie)
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: store.isInList(movie) ? "checkmark" : "plus")
                                .font(.system(size: 19, weight: .semibold))
                            Text(l10n.myList)
                                .font(.lcRegular(10))
                                .foregroundColor(Color(hex: "B3B3B3"))
                        }
                        .foregroundColor(.white)
                    }
                    .buttonStyle(.plain)

                    Button {
                        onSelectMovie(movie)
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: "info.circle")
                                .font(.system(size: 19))
                            Text(store.language == .vi ? "Thông tin" : "Info")
                                .font(.lcRegular(10))
                                .foregroundColor(Color(hex: "B3B3B3"))
                        }
                        .foregroundColor(.white)
                    }
                    .buttonStyle(.plain)
                }
            }

            // Synopsis + Tags
            Text(movie.overview)
                .font(.lcRegular(13))
                .lineSpacing(2.5)
                .foregroundColor(Color(hex: "A3A3A3"))
                .lineLimit(3)

            Text(movie.tags.prefix(4).joined(separator: "  •  "))
                .font(.lcMedium(12))
                .foregroundColor(.white.opacity(0.9))
                .lineLimit(1)
        }
        .padding(.horizontal, 16)
    }
}
