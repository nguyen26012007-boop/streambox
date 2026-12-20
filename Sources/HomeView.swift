import SwiftUI

struct HomeView: View {
    enum HomeFilter: Hashable {
        case all
        case vietnam
        case series
        case movies
        case newHot
    }

    @EnvironmentObject var store: Store
    let onSelectMovie: (Movie) -> Void
    let onPlayMovie: (Movie) -> Void
    let onPlayTrailer: (Movie) -> Void
    let onOpenDownloads: () -> Void
    let onOpenNotifications: () -> Void
    let onOpenAdmin: () -> Void

    @State private var activeFilter: HomeFilter = .all
    @State private var selectedCategory: String? = nil
    @State private var showCategoriesModal = false

    private var allGenres: [String] {
        var seen = Set<String>()
        return store.movies.map(\.genre).filter { seen.insert($0).inserted }
    }

    private var filteredMovies: [Movie] {
        var list = store.movies
        switch activeFilter {
        case .all: break
        case .vietnam: list = list.filter { $0.tags.contains("Phim Việt") }
        case .series: list = list.filter { $0.type == .series }
        case .movies: list = list.filter { $0.type == .single }
        case .newHot: list = list.filter { $0.isRecentlyAdded || $0.isTop10 }
        }
        if let cat = selectedCategory {
            list = list.filter { $0.genre == cat }
        }
        return list
    }

    private var heroMovie: Movie? {
        filteredMovies.first ?? store.movies.first
    }

    private var vietnameseMovies: [Movie] {
        filteredMovies.filter { $0.tags.contains("Phim Việt") }
    }

    private var top10Movies: [Movie] {
        let ranked = filteredMovies.filter(\.isTop10)
        return ranked.isEmpty ? Array(filteredMovies.prefix(5)) : ranked
    }

    private var onlyOnLyCuteMovies: [Movie] {
        let items = filteredMovies.filter(\.isOnlyOnLyCute)
        return items.isEmpty ? filteredMovies : items
    }

    private var seriesMovies: [Movie] {
        filteredMovies.filter { $0.type == .series }
    }

    private var singleMovies: [Movie] {
        filteredMovies.filter { $0.type == .single }
    }

    private var spotlightMovie: Movie? {
        filteredMovies.first(where: { $0.hasTrailer || !$0.localBannerFilename.isEmpty || !$0.backdropURLString.isEmpty })
            ?? filteredMovies.last
            ?? store.movies.last
    }

    var body: some View {
        let l10n = store.l10n
        let ambientColor = heroMovie?.colors.first ?? Color(hex: "3A1818")

        ZStack(alignment: .top) {
            LiquidGlassBackdrop(accent: ambientColor, ambientWash: true)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 22) {
                    headerBar(l10n)
                    filterChipsRow(l10n)

                    if let hero = heroMovie {
                        featuredHeroCard(hero, l10n: l10n)
                    }

                    // Hàng 1: Tiếp tục xem
                    if !store.continueWatchingMovies.isEmpty {
                        continueWatchingShelf(l10n)
                    }

                    // Hàng 2: Phim Việt Nam nổi bật
                    if !vietnameseMovies.isEmpty {
                        standardPosterShelf(
                            title: store.language == .vi ? "Phim Việt Nam nổi bật" : "Vietnamese Cinema",
                            movies: vietnameseMovies
                        )
                    }

                    // Hàng 3: Top 10 hôm nay (số khổng lồ chuẩn Netflix)
                    if !top10Movies.isEmpty {
                        top10Shelf(l10n)
                    }

                    // Hàng 3: Series được xem lại nhiều nhất
                    if !seriesMovies.isEmpty {
                        standardPosterShelf(title: l10n.mostRewatchedSeries, movies: seriesMovies)
                    }

                    // Hàng 4: Chỉ có trên LyCute (Poster cao chuẩn Netflix Originals)
                    if !onlyOnLyCuteMovies.isEmpty {
                        tallOnlyOnShelf(l10n)
                    }

                    // Các hàng phim chia theo từng Thể loại (Hành động, Anime, Kinh dị, Giật gân, Viễn tưởng, Tình cảm, Hài hước, Chính kịch, Gia đình, Tài liệu)
                    if selectedCategory == nil {
                        ForEach(allGenres, id: \.self) { genreName in
                            let genreItems = filteredMovies.filter { $0.genre == genreName }
                            if !genreItems.isEmpty {
                                standardPosterShelf(title: genreName, movies: genreItems)
                            }
                        }
                    }

                    // Hàng cuối: Mới trên LyCute — Banner 16:9 & Trailer
                    if let spot = spotlightMovie {
                        spotlightShelf(spot, l10n: l10n)
                    }
                }
                .padding(.bottom, 96)
            }
        }
        .sheet(isPresented: $showCategoriesModal) {
            categoriesSheet(l10n)
        }
    }

    // MARK: - Authentic Netflix Top Header & Outline Filter Pills

    private func headerBar(_ l10n: L10n) -> some View {
        HStack(spacing: 10) {
            LyCuteBrandIcon(icon: store.appIcon, size: 28)
            Text(l10n.home)
                .font(.lcBold(22))
                .tracking(-0.3)
                .foregroundColor(.white)
            Spacer()
            TopUtilityBarIcons(
                onOpenDownloads: onOpenDownloads,
                onOpenNotifications: onOpenNotifications,
                onOpenAdmin: onOpenAdmin
            )
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private func filterChipsRow(_ l10n: L10n) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                if !vietnameseMovies.isEmpty {
                    filterPill(store.language == .vi ? "Phim Việt" : "Vietnamese", isActive: activeFilter == .vietnam) {
                        activeFilter = activeFilter == .vietnam ? .all : .vietnam
                    }
                }
                filterPill(l10n.filterSeries, isActive: activeFilter == .series) {
                    activeFilter = activeFilter == .series ? .all : .series
                }
                filterPill(l10n.filterMovies, isActive: activeFilter == .movies) {
                    activeFilter = activeFilter == .movies ? .all : .movies
                }
                filterPill(l10n.filterNewHot, isActive: activeFilter == .newHot) {
                    activeFilter = activeFilter == .newHot ? .all : .newHot
                }
                Button {
                    showCategoriesModal = true
                } label: {
                    HStack(spacing: 4) {
                        Text(selectedCategory ?? l10n.filterCategories)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .font(.lcMedium(13))
                    .foregroundColor(selectedCategory != nil ? .black : .white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6.5)
                    .background(
                        Capsule(style: .continuous)
                            .fill(selectedCategory != nil ? Color.white : Color.clear)
                    )
                    .overlay(
                        Capsule(style: .continuous)
                            .stroke(Color.white.opacity(0.45), lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)

                if activeFilter != .all || selectedCategory != nil {
                    Button {
                        activeFilter = .all
                        selectedCategory = nil
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 28, height: 28)
                            .overlay(Circle().stroke(Color.white.opacity(0.45), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private func filterPill(_ title: String, isActive: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.lcMedium(13))
                .foregroundColor(isActive ? .black : .white)
                .padding(.horizontal, 14)
                .padding(.vertical, 6.5)
                .background(
                    Capsule(style: .continuous)
                        .fill(isActive ? Color.white : Color.clear)
                )
                .overlay(
                    Capsule(style: .continuous)
                        .stroke(Color.white.opacity(isActive ? 0 : 0.45), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Authentic Netflix Featured Hero Billboard (2 nút Phát & Danh sách đặt ngang 50/50)

    private func featuredHeroCard(_ movie: Movie, l10n: L10n) -> some View {
        ZStack(alignment: .bottom) {
            LinearGradient(colors: movie.colors, startPoint: .top, endPoint: .bottom)

            SmartArtworkImage(
                localFilename: movie.effectivePosterLocalFile,
                remoteURL: movie.posterURL
            )

            LinearGradient(
                stops: [
                    .init(color: .black.opacity(0.05), location: 0.0),
                    .init(color: .clear, location: 0.35),
                    .init(color: .black.opacity(0.55), location: 0.68),
                    .init(color: .black.opacity(0.94), location: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(spacing: 10) {
                HStack(spacing: 5) {
                    NetflixRibbonMark(size: 16)
                    Text(movie.type == .series ? "SERIES" : "FILM")
                        .font(.lcBold(10.5))
                        .tracking(3.2)
                        .foregroundColor(.white.opacity(0.88))
                }

                Text(movie.title.uppercased())
                    .font(.lcPosterTitle(38))
                    .tracking(0.8)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .shadow(color: .black.opacity(0.85), radius: 8, x: 0, y: 2)
                    .padding(.horizontal, 16)

                Text(movie.tags.prefix(4).joined(separator: "  •  "))
                    .font(.lcMedium(12.5))
                    .foregroundColor(.white.opacity(0.92))
                    .lineLimit(1)
                    .padding(.horizontal, 12)

                // 2 nút đặt NGANG 50/50 bo góc 5pt — đặc trưng 100% Netflix iOS
                HStack(spacing: 10) {
                    Button {
                        onPlayMovie(movie)
                    } label: {
                        HStack(spacing: 7) {
                            Image(systemName: "play.fill")
                                .font(.system(size: 15))
                            Text(l10n.play)
                                .font(.lcSemiBold(15))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 40)
                        .background(Color.white)
                        .foregroundColor(.black)
                        .clipShape(RoundedRectangle(cornerRadius: 4.5, style: .continuous))
                    }
                    .buttonStyle(LiquidGlassPressStyle())

                    Button {
                        store.toggleList(movie)
                    } label: {
                        HStack(spacing: 7) {
                            Image(systemName: store.isInList(movie) ? "checkmark" : "plus")
                                .font(.system(size: 16, weight: .semibold))
                            Text(store.isInList(movie) ? l10n.addedToList : l10n.myList)
                                .font(.lcSemiBold(14.5))
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 40)
                        .background(Color(hex: "333333").opacity(0.86))
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 4.5, style: .continuous))
                    }
                    .buttonStyle(LiquidGlassPressStyle())
                }
                .padding(.horizontal, 14)
                .padding(.top, 2)
            }
            .padding(.bottom, 16)
        }
        .frame(height: 468)
        .frame(maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.white.opacity(0.22), lineWidth: 0.8)
        )
        .shadow(color: .black.opacity(0.65), radius: 22, x: 0, y: 12)
        .padding(.horizontal, 16)
        .contentShape(Rectangle())
        .onTapGesture {
            onSelectMovie(movie)
        }
    }

    // MARK: - Netflix Shelves

    private func top10Shelf(_ l10n: L10n) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(store.language == .vi ? "Top 10 tại Việt Nam hôm nay" : "Top 10 in Vietnam Today")
                .font(.lcBold(18))
                .tracking(-0.2)
                .foregroundColor(.white)
                .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 14) {
                    ForEach(Array(top10Movies.enumerated()), id: \.element.id) { idx, movie in
                        Top10PosterCard(rank: idx + 1, movie: movie) {
                            onSelectMovie(movie)
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private func standardPosterShelf(title: String, iconName: String? = nil, movies: [Movie]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                if let iconName {
                    Image(systemName: iconName)
                        .font(.system(size: 15))
                        .foregroundColor(.white)
                }
                Text(title)
                    .font(.lcBold(18))
                    .tracking(-0.2)
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 8) {
                    ForEach(movies) { movie in
                        Button {
                            onSelectMovie(movie)
                        } label: {
                            PosterView(movie: movie, width: 110, heightRatio: 1.46, cornerRadius: 4)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private func continueWatchingShelf(_ l10n: L10n) -> some View {
        let name = store.currentUser?.shownName ?? "LyCute"
        return VStack(alignment: .leading, spacing: 8) {
            Text(l10n.continueWatchingFor(name))
                .font(.lcBold(18))
                .tracking(-0.2)
                .foregroundColor(.white)
                .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 8) {
                    ForEach(store.continueWatchingMovies) { movie in
                        ContinueWatchingCard(
                            movie: movie,
                            onPlay: { onPlayMovie(movie) },
                            onInfo: { onSelectMovie(movie) }
                        )
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private func tallOnlyOnShelf(_ l10n: L10n) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(l10n.onlyOnLyCute)
                .font(.lcBold(18))
                .tracking(-0.2)
                .foregroundColor(.white)
                .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 8) {
                    ForEach(onlyOnLyCuteMovies) { movie in
                        Button {
                            onSelectMovie(movie)
                        } label: {
                            PosterView(movie: movie, width: 156, heightRatio: 1.85, showBadges: true, cornerRadius: 4)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private func spotlightShelf(_ movie: Movie, l10n: L10n) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(l10n.newOnLyCute)
                .font(.lcBold(18))
                .tracking(-0.2)
                .foregroundColor(.white)
                .padding(.horizontal, 16)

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
                    LinearGradient(colors: [.clear, .black.opacity(0.82)], startPoint: .center, endPoint: .bottom)

                    ZStack {
                        Circle()
                            .fill(Color.black.opacity(0.55))
                            .frame(width: 56, height: 56)
                        Circle()
                            .stroke(Color.white, lineWidth: 1.8)
                            .frame(width: 56, height: 56)
                        Image(systemName: "play.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.white)
                            .offset(x: 2)
                    }

                    VStack {
                        if movie.youtubeTrailerID != nil {
                            HStack {
                                Label(l10n.youtubeTrailer, systemImage: "play.rectangle.fill")
                                    .font(.lcBold(10))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3.5)
                                    .background(Color.lcRed)
                                    .cornerRadius(3)
                                Spacer()
                            }
                            .padding(10)
                        }
                        Spacer()
                        HStack(alignment: .bottom) {
                            Text(movie.title.uppercased())
                                .font(.lcPosterTitle(28))
                                .foregroundColor(.white)
                                .lineLimit(1)
                            Spacer()
                            Text(movie.hasTrailer ? "TRAILER" : "0:52")
                                .font(.caption2.monospacedDigit().bold())
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(Color.black.opacity(0.75))
                                .cornerRadius(3)
                        }
                        .padding(12)
                    }
                }
                .frame(height: 198)
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                .padding(.horizontal, 16)
            }
            .buttonStyle(.plain)
        }
    }

    private func categoriesSheet(_ l10n: L10n) -> some View {
        ZStack {
            Color.black.opacity(0.95).ignoresSafeArea()
            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        Button {
                            selectedCategory = nil
                            showCategoriesModal = false
                        } label: {
                            Text(l10n.allCategories)
                                .font(selectedCategory == nil ? .lcBold(22) : .lcRegular(19))
                                .foregroundColor(selectedCategory == nil ? .white : Color(hex: "9E9E9E"))
                        }
                        ForEach(allGenres, id: \.self) { genre in
                            let cnt = store.movies.filter { $0.genre == genre }.count
                            Button {
                                selectedCategory = genre
                                showCategoriesModal = false
                            } label: {
                                Text("\(genre) (\(cnt))")
                                    .font(selectedCategory == genre ? .lcBold(22) : .lcRegular(19))
                                    .foregroundColor(selectedCategory == genre ? .white : Color(hex: "9E9E9E"))
                            }
                        }
                    }
                    .padding(.top, 56)
                    .padding(.bottom, 100)
                }

                Button {
                    showCategoriesModal = false
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.black)
                        .frame(width: 52, height: 52)
                        .background(Color.white)
                        .clipShape(Circle())
                }
                .padding(.bottom, 28)
            }
        }
    }
}
