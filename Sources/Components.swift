import SwiftUI

enum MainTab: Int, CaseIterable {
    case home
    case clips
    case search
    case myLyCute
}

// MARK: - Brand Logo & Avatar

struct LyCuteBrandIcon: View {
    let icon: AppIconOption
    var size: CGFloat = 30

    var body: some View {
        Image(icon.previewImageName)
            .resizable()
            .scaledToFill()
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.22, style: .continuous))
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
                .foregroundColor(.white.opacity(0.92))
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius ?? (size * 0.2), style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius ?? (size * 0.2), style: .continuous)
                .stroke(Color.white.opacity(0.18), lineWidth: 0.7)
        )
    }
}

// MARK: - Floating Glass Pill Tab Bar (giống thanh tab kính nổi Netflix iOS)

struct FloatingGlassTabBar: View {
    @EnvironmentObject var store: Store
    @Binding var selectedTab: MainTab
    @Namespace private var glassLensNamespace

    var body: some View {
        let l10n = store.l10n
        HStack(spacing: 4) {
            tabButton(tab: .home, title: l10n.home) {
                Image(systemName: selectedTab == .home ? "house.fill" : "house")
                    .font(.system(size: 19, weight: .medium))
            }

            tabButton(tab: .clips, title: l10n.clips) {
                Image(systemName: selectedTab == .clips ? "play.rectangle.on.rectangle.fill" : "play.rectangle.on.rectangle")
                    .font(.system(size: 19, weight: .medium))
            }

            tabButton(tab: .search, title: l10n.search) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 19, weight: selectedTab == .search ? .bold : .medium))
            }

            tabButton(tab: .myLyCute, title: l10n.myLyCute) {
                ProfileAvatarView(
                    preset: store.currentUser?.avatar ?? .noir,
                    size: 22,
                    cornerRadius: 4
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(selectedTab == .myLyCute ? Color.white : Color.clear, lineWidth: 1.5)
                )
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 6)
        .liquidGlassCapsule(tint: .white, tintOpacity: 0.11, darkBackdrop: 0.34, shadowRadius: 20)
        .padding(.horizontal, 18)
        .padding(.bottom, 6)
    }

    private func tabButton<Icon: View>(
        tab: MainTab,
        title: String,
        @ViewBuilder icon: () -> Icon
    ) -> some View {
        let isSelected = selectedTab == tab
        return Button {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                selectedTab = tab
            }
        } label: {
            VStack(spacing: 3) {
                icon()
                    .frame(height: 22)
                Text(title)
                    .font(.system(size: 10, weight: isSelected ? .semibold : .regular))
                    .lineLimit(1)
            }
            .foregroundColor(isSelected ? .white : .white.opacity(0.64))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 7)
            .background {
                if isSelected {
                    Capsule(style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.28), Color.white.opacity(0.10)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .overlay(
                            Capsule(style: .continuous)
                                .strokeBorder(Color.white.opacity(0.32), lineWidth: 0.7)
                        )
                        .matchedGeometryEffect(id: "ActiveGlassLens", in: glassLensNamespace)
                }
            }
        }
        .buttonStyle(LiquidGlassPressStyle())
    }
}

// MARK: - Top Utility Icons (Cast, Downloads, Bell, Admin)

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
                                .offset(x: 7, y: -6)
                        }
                    }
                }
            }

            Image(systemName: "airplayvideo")
                .font(.system(size: 19, weight: .medium))
                .foregroundColor(.white)

            Button(action: onOpenDownloads) {
                Image(systemName: "arrow.down.to.line")
                    .font(.system(size: 19, weight: .medium))
                    .foregroundColor(.white)
            }

            Button(action: onOpenNotifications) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "bell")
                        .font(.system(size: 19, weight: .medium))
                        .foregroundColor(.white)
                    if store.isAdmin && !store.pendingAccounts.isEmpty {
                        Circle()
                            .fill(Color.lcRed)
                            .frame(width: 7, height: 7)
                            .offset(x: 2, y: -2)
                    }
                }
            }
        }
    }
}

// MARK: - Poster Cards

struct PosterView: View {
    @EnvironmentObject var store: Store
    let movie: Movie
    var width: CGFloat = 114
    var heightRatio: CGFloat = 1.48
    var showBadges: Bool = true
    var cornerRadius: CGFloat = 6

    var body: some View {
        let height = width * heightRatio
        ZStack {
            LinearGradient(colors: movie.colors, startPoint: .topLeading, endPoint: .bottomTrailing)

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
                colors: [.black.opacity(0.08), .clear, .black.opacity(0.84)],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(spacing: 0) {
                if showBadges {
                    HStack(alignment: .top) {
                        if movie.isTop10 {
                            VStack(spacing: -2) {
                                Text("TOP")
                                    .font(.system(size: 7, weight: .black))
                                Text("10")
                                    .font(.system(size: 10, weight: .black))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 3)
                            .background(Color.lcRed)
                            .cornerRadius(3)
                        }
                        Spacer()
                    }
                    .padding(6)
                }

                Spacer()

                VStack(spacing: 5) {
                    Text(movie.title.uppercased())
                        .font(.system(size: width > 140 ? 18 : 12, weight: .black))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .shadow(color: .black.opacity(0.8), radius: 3, x: 0, y: 1)
                        .padding(.horizontal, 6)

                    if showBadges && movie.isRecentlyAdded {
                        Text(store.l10n.recentlyAdded)
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(Color.lcRed)
                            .cornerRadius(3)
                    }
                }
                .padding(.bottom, 8)
            }
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}

struct LandscapeThumbView: View {
    let movie: Movie
    var imageURL: URL? = nil
    var width: CGFloat = 132
    var height: CGFloat = 74
    var showRecentlyAdded: Bool = false
    var showPlayCenter: Bool = false

    @EnvironmentObject var store: Store

    var body: some View {
        ZStack {
            LinearGradient(colors: movie.colors, startPoint: .topLeading, endPoint: .bottomTrailing)

            if let url = imageURL ?? movie.backdropURL {
                AsyncImage(url: url) { phase in
                    if case .success(let image) = phase {
                        image
                            .resizable()
                            .scaledToFill()
                    }
                }
            }

            LinearGradient(
                colors: [.black.opacity(0.1), .black.opacity(0.55)],
                startPoint: .top,
                endPoint: .bottom
            )

            if showPlayCenter {
                Image(systemName: "play.fill")
                    .font(.system(size: 13))
                    .foregroundColor(.white)
                    .offset(x: 1)
                    .liquidGlassCircle(size: 36, tint: .white, tintOpacity: 0.14, darkBackdrop: 0.30)
            } else {
                VStack {
                    Spacer()
                    Text(movie.title.uppercased())
                        .font(.system(size: 11, weight: .black))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .padding(.horizontal, 6)
                        .padding(.bottom, showRecentlyAdded ? 2 : 6)
                    if showRecentlyAdded {
                        Text(store.l10n.recentlyAdded)
                            .font(.system(size: 8, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.lcRed)
                            .cornerRadius(2)
                            .padding(.bottom, 4)
                    }
                }
            }
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
    }
}

// MARK: - Continue Watching Card (giống hệt ảnh #5 và #7: nút Play giữa, thanh đỏ, chân card i | ⋮)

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
                    PosterView(movie: movie, width: 116, heightRatio: 1.38, showBadges: false, cornerRadius: 0)

                    Image(systemName: "play.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                        .offset(x: 2)
                        .liquidGlassCircle(size: 50, tint: .white, tintOpacity: 0.14, darkBackdrop: 0.32)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)

                    VStack(spacing: 0) {
                        Spacer()
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Rectangle().fill(Color.white.opacity(0.28))
                                Rectangle()
                                    .fill(Color.lcRed)
                                    .frame(width: geo.size.width * fraction)
                            }
                        }
                        .frame(height: 3)
                    }
                }
                .frame(width: 116, height: 160)
                .clipped()
            }
            .buttonStyle(.plain)

            HStack(spacing: 0) {
                Button(action: onInfo) {
                    Image(systemName: "info.circle")
                        .font(.system(size: 18))
                        .foregroundColor(.white.opacity(0.9))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .buttonStyle(.plain)

                Rectangle()
                    .fill(Color.white.opacity(0.12))
                    .frame(width: 0.7, height: 22)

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
                        .foregroundColor(.white.opacity(0.9))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .frame(width: 116, height: 38)
            .background(Color(hex: "181818"))
        }
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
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
                            .font(.system(size: 48))
                            .foregroundColor(.secondary)
                        Text(l10n.downloads)
                            .font(.title3.bold())
                        Text(l10n.noDownloadsYet)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(store.downloadedMovies) { movie in
                            HStack(spacing: 12) {
                                LandscapeThumbView(movie: movie, width: 112, height: 64, showPlayCenter: true)
                                    .onTapGesture {
                                        dismiss()
                                        onPlayMovie(movie)
                                    }
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(movie.title).font(.headline)
                                    Text("\(movie.rating) • \(movie.infoSummary(l10n))")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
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
                                        .foregroundColor(.secondary)
                                }
                                .buttonStyle(.borderless)
                            }
                            .listRowBackground(Color.lcSurface)
                        }
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .background(Color.lcBackground.ignoresSafeArea())
            .navigationTitle(l10n.downloads)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(l10n.done) { dismiss() }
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
                                    .foregroundColor(.orange)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("\(store.pendingAccounts.count) \(l10n.pendingApproval)")
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    Text(store.pendingAccounts.map(\.username).joined(separator: ", "))
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .listRowBackground(Color.lcSurface)
                    }
                }

                Section(l10n.newOnLyCute) {
                    ForEach(store.movies.prefix(5)) { movie in
                        Button {
                            dismiss()
                            onSelectMovie(movie)
                        } label: {
                            HStack(spacing: 12) {
                                LandscapeThumbView(movie: movie, width: 100, height: 58)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(l10n.recentlyAdded)
                                        .font(.caption2.bold())
                                        .foregroundColor(.lcRed)
                                    Text(movie.title)
                                        .font(.subheadline.bold())
                                        .foregroundColor(.white)
                                    Text(movie.tagline.isEmpty ? movie.genre : movie.tagline)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .lineLimit(1)
                                }
                            }
                        }
                        .listRowBackground(Color.lcSurface)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.lcBackground.ignoresSafeArea())
            .navigationTitle(l10n.notifications)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(l10n.done) { dismiss() }
                }
            }
        }
    }
}
