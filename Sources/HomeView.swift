import SwiftUI

struct HomeView: View {
    enum HomeFilter: Hashable {
        case all
        case series
        case movies
        case newHot
    }

    @EnvironmentObject var store: Store
    let onSelectMovie: (Movie) -> Void
    let onPlayMovie: (Movie) -> Void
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

    private var onlyOnLyCuteMovies: [Movie] {
        let items = filteredMovies.filter(\.isOnlyOnLyCute)
        return items.isEmpty ? filteredMovies : items
    }

    private var seriesMovies: [Movie] {
        filteredMovies.filter { $0.type == .series }
    }

    private var spotlightMovie: Movie? {
        filteredMovies.last ?? store.movies.last
    }

    var body: some View {
        let l10n = store.l10n
        let ambientColor = heroMovie?.colors.first ?? Color(hex: "333333")

        ZStack(alignment: .top) {
            Color.lcBackground.ignoresSafeArea()

            // Hiệu ứng màu nền trên đỉnh giống ảnh #10 Netflix
            LinearGradient(
                colors: [ambientColor.opacity(0.65), ambientColor.opacity(0.22), Color.lcBackground],
                startPoint: .top,
                endPoint: .center
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 22) {
                    headerBar(l10n)
                    filterChipsRow(l10n)

                    if let hero = heroMovie {
                        featuredHeroCard(hero, l10n: l10n)
                    }

                    // Hàng 1: Series được xem lại nhiều nhất
                    if !seriesMovies.isEmpty {
                        standardPosterShelf(title: l10n.mostRewatchedSeries, movies: seriesMovies)
                    }

                    // Hàng 2: Có thể bạn sẽ mê các tác phẩm này (icon thumbs-up như ảnh #7)
                    if !filteredMovies.isEmpty {
                        standardPosterShelf(
                            title: l10n.youMightLove,
                            iconName: "hand.thumbsup.fill",
                            movies: Array(filteredMovies.reversed())
                        )
                    }

                    // Hàng 3: Danh sách Tiếp tục xem của [Tên hồ sơ] (card i | ⋮ như ảnh #7)
                    if !store.continueWatchingMovies.isEmpty {
                        continueWatchingShelf(l10n)
                    }

                    // Hàng 4: Chỉ có trên LyCute (Poster cao ấn tượng như ảnh #9)
                    if !onlyOnLyCuteMovies.isEmpty {
                        tallOnlyOnShelf(l10n)
                    }

                    // Hàng 5: Mới thêm / Top 10 (như ảnh #8)
                    if !filteredMovies.isEmpty {
                        standardPosterShelf(title: l10n.recentlyAdded, movies: filteredMovies)
                    }

                    // Hàng 6: Mới trên LyCute — thẻ Spotlight 16:9 nổi bật (như ảnh #8 Tantara)
                    if let spot = spotlightMovie {
                        spotlightShelf(spot, l10n: l10n)
                    }

                    // Các hàng theo thể loại
                    ForEach(allGenres, id: \.self) { genre in
                        let genreMovies = filteredMovies.filter { $0.genre == genre }
                        if !genreMovies.isEmpty {
                            standardPosterShelf(title: genre, movies: genreMovies)
                        }
                    }
                }
                .padding(.bottom, 108)
            }
        }
        .sheet(isPresented: $showCategoriesModal) {
            categoriesSheet(l10n)
        }
    }

    // MARK: - Top Header & Filter Pills (Ảnh #10)

    private func headerBar(_ l10n: L10n) -> some View {
        HStack(spacing: 10) {
            LyCuteBrandIcon(icon: store.appIcon, size: 30)
            Text(l10n.home)
                .font(.system(size: 23, weight: .bold))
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
            HStack(spacing: 9) {
                filterPill(l10n.filterAll, isActive: activeFilter == .all && selectedCategory == nil) {
                    activeFilter = .all
                    selectedCategory = nil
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
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .liquidGlassCapsule(tint: .white, tintOpacity: selectedCategory != nil ? 0.22 : 0.08, darkBackdrop: 0.28, shadowRadius: 6)
                }
                .buttonStyle(LiquidGlassPressStyle())
            }
            .padding(.horizontal, 16)
        }
    }

    private func filterPill(_ title: String, isActive: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(isActive ? .black : .white)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background {
                    if isActive {
                        Capsule(style: .continuous)
                            .fill(Color.white.opacity(0.95))
                    } else {
                        Color.clear
                            .liquidGlassCapsule(tint: .white, tintOpacity: 0.08, darkBackdrop: 0.28, shadowRadius: 6)
                    }
                }
                .clipShape(Capsule(style: .continuous))
        }
        .buttonStyle(LiquidGlassPressStyle())
    }

    // MARK: - Featured Hero Card (Ảnh #10)

    private func featuredHeroCard(_ movie: Movie, l10n: L10n) -> some View {
        ZStack(alignment: .bottom) {
            LinearGradient(colors: movie.colors, startPoint: .top, endPoint: .bottom)

            if let url = movie.posterURL {
                AsyncImage(url: url) { phase in
                    if case .success(let image) = phase {
                        image
                            .resizable()
                            .scaledToFill()
                    }
                }
            }

            LinearGradient(
                colors: [.black.opacity(0.05), .black.opacity(0.25), .black.opacity(0.92)],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(spacing: 12) {
                if movie.isOnlyOnLyCute {
                    HStack(spacing: 5) {
                        LyCuteBrandIcon(icon: store.appIcon, size: 16)
                        Text(movie.type == .series ? "LYCUTE SERIES" : "LYCUTE FILM")
                            .font(.system(size: 11, weight: .bold))
                            .tracking(2)
                            .foregroundColor(.white.opacity(0.9))
                    }
                }

                Text(movie.title.uppercased())
                    .font(.system(size: 32, weight: .black))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .shadow(color: .black.opacity(0.75), radius: 6, x: 0, y: 2)
                    .padding(.horizontal, 16)

                Text(movie.tags.prefix(4).joined(separator: " • "))
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.white.opacity(0.9))
                    .lineLimit(1)

                VStack(spacing: 10) {
                    Button {
                        onPlayMovie(movie)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "play.fill")
                                .font(.system(size: 15))
                            Text(movie.type == .series ? l10n.playSeries : l10n.play)
                                .font(.system(size: 16, weight: .bold))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(Color.white)
                        .foregroundColor(.black)
                        .clipShape(Capsule())
                    }

                    Button {
                        store.toggleList(movie)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: store.isInList(movie) ? "checkmark" : "plus")
                                .font(.system(size: 16, weight: .semibold))
                            Text(store.isInList(movie) ? l10n.addedToList : l10n.myList)
                                .font(.system(size: 16, weight: .bold))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .foregroundColor(.white)
                        .liquidGlassCapsule(tint: .white, tintOpacity: 0.14, darkBackdrop: 0.28, shadowRadius: 10)
                    }
                    .buttonStyle(LiquidGlassPressStyle())
                }
                .padding(.horizontal, 16)
            }
            .padding(.bottom, 18)
        }
        .frame(height: 455)
        .frame(maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.42), Color.white.opacity(0.08), Color.white.opacity(0.22)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: .black.opacity(0.55), radius: 18, x: 0, y: 10)
        .padding(.horizontal, 16)
        .contentShape(Rectangle())
        .onTapGesture {
            onSelectMovie(movie)
        }
    }

    // MARK: - Shelves (Ảnh #7, #8, #9)

    private func standardPosterShelf(title: String, iconName: String? = nil, movies: [Movie]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                if let iconName {
                    Image(systemName: iconName)
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                }
                Text(title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 9) {
                    ForEach(movies) { movie in
                        Button {
                            onSelectMovie(movie)
                        } label: {
                            PosterView(movie: movie, width: 114, heightRatio: 1.48)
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
        return VStack(alignment: .leading, spacing: 10) {
            Text(l10n.continueWatchingFor(name))
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 10) {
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
        VStack(alignment: .leading, spacing: 10) {
            Text(l10n.onlyOnLyCute)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 10) {
                    ForEach(onlyOnLyCuteMovies) { movie in
                        Button {
                            onSelectMovie(movie)
                        } label: {
                            PosterView(movie: movie, width: 168, heightRatio: 1.85, showBadges: true, cornerRadius: 8)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private func spotlightShelf(_ movie: Movie, l10n: L10n) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(l10n.newOnLyCute)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 16)

            Button {
                store.markTrailerWatched(movie)
                onPlayMovie(movie)
            } label: {
                ZStack {
                    LinearGradient(colors: movie.colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                    if let url = movie.backdropURL {
                        AsyncImage(url: url) { phase in
                            if case .success(let image) = phase {
                                image.resizable().scaledToFill()
                            }
                        }
                    }
                    LinearGradient(colors: [.clear, .black.opacity(0.75)], startPoint: .center, endPoint: .bottom)

                    Image(systemName: "play.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.white)
                        .offset(x: 2)
                        .liquidGlassCircle(size: 58, tint: .white, tintOpacity: 0.14, darkBackdrop: 0.30)

                    VStack {
                        Spacer()
                        HStack(alignment: .bottom) {
                            Text(movie.title)
                                .font(.system(size: 26, weight: .black))
                                .foregroundColor(.white)
                                .lineLimit(1)
                            Spacer()
                            Text("0:52")
                                .font(.caption.monospacedDigit().bold())
                                .foregroundColor(.white)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(Color.black.opacity(0.7))
                                .cornerRadius(4)
                        }
                        .padding(14)
                    }
                }
                .frame(height: 210)
                .frame(maxWidth: .infinity)
                .clipped()
            }
            .buttonStyle(.plain)
        }
    }

    private func categoriesSheet(_ l10n: L10n) -> some View {
        ZStack {
            Color.black.opacity(0.95).ignoresSafeArea()
            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 22) {
                        Button {
                            selectedCategory = nil
                            showCategoriesModal = false
                        } label: {
                            Text(l10n.allCategories)
                                .font(.title3.weight(selectedCategory == nil ? .bold : .regular))
                                .foregroundColor(selectedCategory == nil ? .white : .white.opacity(0.7))
                        }
                        ForEach(allGenres, id: \.self) { genre in
                            Button {
                                selectedCategory = genre
                                showCategoriesModal = false
                            } label: {
                                Text(genre)
                                    .font(.title3.weight(selectedCategory == genre ? .bold : .regular))
                                    .foregroundColor(selectedCategory == genre ? .white : .white.opacity(0.7))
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
