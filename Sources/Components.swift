import SwiftUI

enum MainTab: Int, CaseIterable {
    case home
    case clips
    case search
    case myLyCute
}

// MARK: - Brand Logo & Netflix Mark

struct LyCuteBrandIcon: View {
    let icon: AppIconOption
    var size: CGFloat = 30

    var body: some View {
        Image(icon.previewImageName)
            .resizable()
            .scaledToFill()
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.2, style: .continuous))
    }
}

/// Biểu tượng chữ N đỏ chuẩn Netflix cho góc poster và dòng "N SERIES / N FILM".
struct NetflixRibbonMark: View {
    var size: CGFloat = 14

    var body: some View {
        Text("N")
            .font(.system(size: size, weight: .black))
            .foregroundColor(.lcRed)
            .shadow(color: .black.opacity(0.75), radius: 2, x: 0, y: 1)
    }
}

struct ProfileAvatarView: View {
    let preset: AvatarPreset
    var size: CGFloat = 32
    var cornerRadius: CGFloat? = nil

    var body: some View {
        ZStack {
            LinearGradient(colors: preset.colors, startPoint: .topLeading, endPoint: .bottomTrailing)
            Image(systemName: preset.symbol)
                .font(.system(size: size * 0.46, weight: .semibold))
                .foregroundColor(.white.opacity(0.95))
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius ?? (size * 0.14), style: .continuous))
    }
}

// MARK: - Authentic Netflix iOS Docked Bottom Tab Bar

struct FloatingGlassTabBar: View {
    @EnvironmentObject var store: Store
    @Binding var selectedTab: MainTab

    var body: some View {
        let l10n = store.l10n
        VStack(spacing: 0) {
            Rectangle()
                .fill(Color.white.opacity(0.09))
                .frame(height: 0.5)

            HStack(spacing: 0) {
                tabButton(tab: .home, title: l10n.home) {
                    Image(systemName: selectedTab == .home ? "house.fill" : "house")
                        .font(.system(size: 20, weight: .regular))
                }

                tabButton(tab: .clips, title: l10n.clips) {
                    Image(systemName: selectedTab == .clips ? "play.rectangle.on.rectangle.fill" : "play.rectangle.on.rectangle")
                        .font(.system(size: 20, weight: .regular))
                }

                tabButton(tab: .search, title: l10n.search) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 20, weight: selectedTab == .search ? .semibold : .regular))
                }

                tabButton(tab: .myLyCute, title: l10n.myLyCute) {
                    ProfileAvatarView(
                        preset: store.currentUser?.avatar ?? .noir,
                        size: 22,
                        cornerRadius: 4
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .stroke(selectedTab == .myLyCute ? Color.white : Color.clear, lineWidth: 1.5)
                    )
                }
            }
            .padding(.top, 8)
            .padding(.bottom, 6)
            .padding(.horizontal, 6)
        }
        .background(
            ZStack {
                Rectangle().fill(.ultraThinMaterial)
                Color(hex: "121212").opacity(0.86)
            }
            .ignoresSafeArea(edges: .bottom)
        )
    }

    private func tabButton<Icon: View>(
        tab: MainTab,
        title: String,
        @ViewBuilder icon: () -> Icon
    ) -> some View {
        let isSelected = selectedTab == tab
        return Button {
            selectedTab = tab
        } label: {
            VStack(spacing: 4) {
                icon()
                    .frame(height: 23)
                Text(title)
                    .font(isSelected ? .lcSemiBold(9.5) : .lcRegular(9.5))
                    .lineLimit(1)
            }
            .foregroundColor(isSelected ? .white : Color(hex: "8C8C8C"))
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Authentic Netflix Top Utility Icons (Clean Bare Icons, No Glass Bubbles)

struct TopUtilityBarIcons: View {
    @EnvironmentObject var store: Store
    let onOpenDownloads: () -> Void
    let onOpenNotifications: () -> Void
    let onOpenAdmin: (() -> Void)?

    init(
        onOpenDownloads: @escaping () -> Void,
        onOpenNotifications: @escaping () -> Void,
        onOpenAdmin: (() -> Void)? = nil
    ) {
        self.onOpenDownloads = onOpenDownloads
        self.onOpenNotifications = onOpenNotifications
        self.onOpenAdmin = onOpenAdmin
    }

    var body: some View {
        HStack(spacing: 18) {
            if store.isAdmin, let onOpenAdmin {
                Button(action: onOpenAdmin) {
                    ZStack(alignment: .topTrailing) {
                        Image(systemName: "shield.lefthalf.filled")
                            .font(.system(size: 19, weight: .medium))
                            .foregroundColor(.lcRed)
                        if !store.pendingAccounts.isEmpty {
                            Text("\(store.pendingAccounts.count)")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 4)
                                .padding(.vertical, 1)
                                .background(Color.lcRed)
                                .clipShape(Capsule())
                                .offset(x: 6, y: -5)
                        }
                    }
                }
                .buttonStyle(.plain)
            }

            Image(systemName: "airplayvideo")
                .font(.system(size: 19, weight: .regular))
                .foregroundColor(.white)

            Button(action: onOpenDownloads) {
                Image(systemName: "arrow.down.to.line")
                    .font(.system(size: 19, weight: .regular))
                    .foregroundColor(.white)
            }
            .buttonStyle(.plain)

            Button(action: onOpenNotifications) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "bell")
                        .font(.system(size: 19, weight: .regular))
                        .foregroundColor(.white)
                    if store.isAdmin && !store.pendingAccounts.isEmpty {
                        Circle()
                            .fill(Color.lcRed)
                            .frame(width: 7, height: 7)
                            .offset(x: 2, y: -2)
                    }
                }
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Netflix Poster Cards (Góc bo 4pt sắc nét, nhãn N & TOP 10 & Mới thêm đúng chuẩn Netflix)

struct PosterView: View {
    @EnvironmentObject var store: Store
    let movie: Movie
    var width: CGFloat = 110
    var heightRatio: CGFloat = 1.46
    var showBadges: Bool = true
    var cornerRadius: CGFloat = 4

    var body: some View {
        let height = width * heightRatio
        ZStack {
            LinearGradient(colors: movie.colors, startPoint: .topLeading, endPoint: .bottomTrailing)

            SmartArtworkImage(
                localFilename: movie.effectivePosterLocalFile,
                remoteURL: movie.posterURL
            )

            LinearGradient(
                colors: [.black.opacity(0.08), .clear, .black.opacity(0.88)],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(spacing: 0) {
                if showBadges {
                    HStack(alignment: .top) {
                        if movie.isOnlyOnLyCute {
                            NetflixRibbonMark(size: width > 140 ? 19 : 14)
                                .padding(.leading, 6)
                                .padding(.top, 4)
                        }
                        Spacer()
                        if movie.isTop10 {
                            VStack(spacing: -2) {
                                Text("TOP")
                                    .font(.system(size: 7, weight: .black))
                                Text("10")
                                    .font(.system(size: 10.5, weight: .black))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 4.5)
                            .padding(.vertical, 3)
                            .background(Color.lcRed)
                            .cornerRadius(2)
                        }
                    }
                }

                Spacer()

                VStack(spacing: 0) {
                    Text(movie.title.uppercased())
                        .font(.lcPosterTitle(width > 140 ? 22 : 14.5))
                        .tracking(0.3)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .shadow(color: .black.opacity(0.95), radius: 4, x: 0, y: 1)
                        .padding(.horizontal, 6)
                        .padding(.bottom, (showBadges && movie.isRecentlyAdded) ? 6 : 8)

                    if showBadges && movie.isRecentlyAdded {
                        Text(store.l10n.recentlyAdded)
                            .font(.lcBold(8.5))
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2.5)
                            .background(Color.lcRed)
                            .clipShape(RoundedRectangle(cornerRadius: 2, style: .continuous))
                    }
                }
            }
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}

// MARK: - Netflix Top 10 Ranked Card (Số khổng lồ viền xám chồng mép trái poster)

struct Top10PosterCard: View {
    let rank: Int
    let movie: Movie
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            ZStack(alignment: .bottomLeading) {
                // Số thứ hạng lớn chuẩn Netflix
                ZStack {
                    Text("\(rank)")
                        .font(.system(size: 98, weight: .black, design: .rounded))
                        .foregroundColor(Color(hex: "141414"))
                    Text("\(rank)")
                        .font(.system(size: 98, weight: .black, design: .rounded))
                        .foregroundColor(.clear)
                        .overlay(
                            Text("\(rank)")
                                .font(.system(size: 98, weight: .black, design: .rounded))
                                .foregroundColor(Color.white.opacity(0.65))
                                .mask(
                                    Text("\(rank)")
                                        .font(.system(size: 98, weight: .black, design: .rounded))
                                )
                        )
                }
                .shadow(color: .black.opacity(0.9), radius: 2, x: 2, y: 0)
                .offset(x: rank >= 10 ? -6 : 2, y: 14)

                PosterView(movie: movie, width: 106, heightRatio: 1.46, showBadges: true, cornerRadius: 4)
                    .padding(.leading, rank >= 10 ? 44 : 36)
            }
            .frame(height: 158, alignment: .bottom)
        }
        .buttonStyle(.plain)
    }
}

struct LandscapeThumbView: View {
    let movie: Movie
    var imageURL: URL? = nil
    var width: CGFloat = 136
    var height: CGFloat = 76
    var showRecentlyAdded: Bool = false
    var showPlayCenter: Bool = false
    var progress: Double? = nil

    @EnvironmentObject var store: Store

    var body: some View {
        ZStack {
            LinearGradient(colors: movie.colors, startPoint: .topLeading, endPoint: .bottomTrailing)

            SmartArtworkImage(
                localFilename: imageURL == nil ? movie.effectiveBannerLocalFile : "",
                remoteURL: imageURL ?? movie.backdropURL
            )

            LinearGradient(
                colors: [.black.opacity(0.08), .black.opacity(0.5)],
                startPoint: .top,
                endPoint: .bottom
            )

            if showPlayCenter {
                ZStack {
                    Circle()
                        .fill(Color.black.opacity(0.55))
                        .frame(width: 34, height: 34)
                    Circle()
                        .stroke(Color.white, lineWidth: 1.4)
                        .frame(width: 34, height: 34)
                    Image(systemName: "play.fill")
                        .font(.system(size: 13))
                        .foregroundColor(.white)
                        .offset(x: 1)
                }
            } else if showRecentlyAdded {
                VStack {
                    Spacer()
                    Text(store.l10n.recentlyAdded)
                        .font(.lcBold(8))
                        .foregroundColor(.white)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(Color.lcRed)
                        .cornerRadius(2)
                        .padding(.bottom, 4)
                }
            }

            if let progress, progress > 0.01 {
                VStack {
                    Spacer()
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Rectangle().fill(Color.white.opacity(0.28))
                            Rectangle()
                                .fill(Color.lcRed)
                                .frame(width: geo.size.width * min(1, max(0.05, progress)))
                        }
                    }
                    .frame(height: 2.5)
                }
            }
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
    }
}

// MARK: - Authentic Netflix Continue Watching Card (Góc bo 4pt, Play vòng tròn trắng, thanh đỏ, chân #191919 i | ⋮)

struct ContinueWatchingCard: View {
    @EnvironmentObject var store: Store
    let movie: Movie
    let onPlay: () -> Void
    let onInfo: () -> Void

    var body: some View {
        let resumeReq = store.resumeRequest(for: movie)
        let fraction = max(0.08, store.progressFraction(for: movie, episode: resumeReq?.episode))
        let l10n = store.l10n

        VStack(spacing: 0) {
            Button(action: onPlay) {
                ZStack(alignment: .bottom) {
                    PosterView(movie: movie, width: 112, heightRatio: 1.40, showBadges: false, cornerRadius: 0)

                    ZStack {
                        Circle()
                            .fill(Color.black.opacity(0.55))
                            .frame(width: 50, height: 50)
                        Circle()
                            .stroke(Color.white, lineWidth: 1.8)
                            .frame(width: 50, height: 50)
                        Image(systemName: "play.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                            .offset(x: 2)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                    VStack(spacing: 0) {
                        Spacer()
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Rectangle().fill(Color(hex: "4D4D4D"))
                                Rectangle()
                                    .fill(Color.lcRed)
                                    .frame(width: geo.size.width * fraction)
                            }
                        }
                        .frame(height: 3)
                    }
                }
                .frame(width: 112, height: 156)
                .clipped()
            }
            .buttonStyle(.plain)

            HStack(spacing: 0) {
                Button(action: onInfo) {
                    Image(systemName: "info.circle")
                        .font(.system(size: 18))
                        .foregroundColor(.white.opacity(0.88))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .buttonStyle(.plain)

                Menu {
                    Button(action: onPlay) {
                        Label(l10n.resumeWatch, systemImage: "play.fill")
                    }
                    Button(action: onInfo) {
                        Label(l10n.detailsAndMore, systemImage: "info.circle")
                    }
                    Button {
                        store.toggleList(movie)
                    } label: {
                        Label(
                            store.isInList(movie) ? l10n.addedToList : l10n.myList,
                            systemImage: store.isInList(movie) ? "checkmark" : "plus"
                        )
                    }
                    Button(role: .destructive) {
                        store.removeFromContinueWatching(movie)
                    } label: {
                        Label(l10n.removeFromContinue, systemImage: "xmark.circle")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .rotationEffect(.degrees(90))
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.88))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .frame(width: 112, height: 38)
            .background(Color(hex: "191919"))
        }
        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
    }
}

// MARK: - Downloads & Notifications Sheets

struct DownloadsSheetView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    let onSelectMovie: (Movie) -> Void
    let onPlayMovie: (Movie) -> Void

    var body: some View {
        let l10n = store.l10n
        NavigationStack {
            Group {
                if store.downloadedMovies.isEmpty {
                    VStack(spacing: 14) {
                        Image(systemName: "arrow.down.circle")
                            .font(.system(size: 52))
                            .foregroundColor(Color(hex: "555555"))
                        Text(l10n.downloads)
                            .font(.lcBold(19))
                            .foregroundColor(.white)
                        Text(l10n.noDownloadsYet)
                            .font(.lcRegular(14))
                            .foregroundColor(Color.lcMuted)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(store.downloadedMovies) { movie in
                            HStack(spacing: 12) {
                                LandscapeThumbView(movie: movie, width: 116, height: 66, showPlayCenter: true)
                                    .onTapGesture {
                                        dismiss()
                                        onPlayMovie(movie)
                                    }
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(movie.title)
                                        .font(.lcSemiBold(15))
                                        .foregroundColor(.white)
                                    Text("\(movie.rating) • \(movie.infoSummary(l10n))")
                                        .font(.lcRegular(12))
                                        .foregroundColor(Color.lcMuted)
                                }
                                .onTapGesture {
                                    dismiss()
                                    onSelectMovie(movie)
                                }
                                Spacer()
                                Button {
                                    store.toggleDownload(movie)
                                } label: {
                                    Image(systemName: "trash")
                                        .foregroundColor(Color.lcMuted)
                                }
                                .buttonStyle(.borderless)
                            }
                            .listRowBackground(Color.black)
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle(l10n.downloads)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(l10n.done) { dismiss() }
                        .foregroundColor(.white)
                }
            }
        }
    }
}

struct NotificationsSheetView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    let onSelectMovie: (Movie) -> Void
    let onOpenAdmin: () -> Void

    var body: some View {
        let l10n = store.l10n
        NavigationStack {
            List {
                if store.isAdmin && !store.pendingAccounts.isEmpty {
                    Section(l10n.adminPanel) {
                        Button {
                            dismiss()
                            onOpenAdmin()
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "person.badge.clock.fill")
                                    .font(.title2)
                                    .foregroundColor(.lcRed)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("\(store.pendingAccounts.count) \(l10n.pendingApproval)")
                                        .font(.lcSemiBold(15))
                                        .foregroundColor(.white)
                                    Text(store.pendingAccounts.map(\.username).joined(separator: ", "))
                                        .font(.lcRegular(12))
                                        .foregroundColor(Color.lcMuted)
                                }
                            }
                        }
                        .listRowBackground(Color.black)
                    }
                }

                Section(l10n.newOnLyCute) {
                    ForEach(store.movies.prefix(5)) { movie in
                        Button {
                            dismiss()
                            onSelectMovie(movie)
                        } label: {
                            HStack(spacing: 12) {
                                LandscapeThumbView(movie: movie, width: 108, height: 62)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(l10n.recentlyAdded)
                                        .font(.lcBold(10))
                                        .foregroundColor(.lcRed)
                                    Text(movie.title)
                                        .font(.lcSemiBold(14.5))
                                        .foregroundColor(.white)
                                    Text(movie.tagline.isEmpty ? movie.genre : movie.tagline)
                                        .font(.lcRegular(12))
                                        .foregroundColor(Color.lcMuted)
                                        .lineLimit(1)
                                }
                            }
                        }
                        .listRowBackground(Color.black)
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(Color.black.ignoresSafeArea())
            .navigationTitle(l10n.notifications)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(l10n.done) { dismiss() }
                        .foregroundColor(.white)
                }
            }
        }
    }
}
