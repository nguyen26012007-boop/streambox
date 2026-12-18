import SwiftUI

/// Tab LyCute của tôi — giống ảnh #5: Header avatar + tên ⌄, thẻ Tải xuống, Tiếp tục xem, Danh sách của tôi, Trailer bạn đã xem.
struct MyLyCuteView: View {
    @EnvironmentObject var store: Store
    let onSelectMovie: (Movie) -> Void
    let onPlayMovie: (Movie) -> Void
    let onOpenProfileSettings: () -> Void
    let onOpenDownloads: () -> Void
    let onOpenNotifications: () -> Void
    let onOpenAdmin: () -> Void

    @State private var showAllMyList = false

    var body: some View {
        let l10n = store.l10n
        let user = store.currentUser

        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                // Header: Avatar + Profile Name ⌄ + icons
                HStack(spacing: 10) {
                    Button(action: onOpenProfileSettings) {
                        HStack(spacing: 10) {
                            ProfileAvatarView(preset: user?.avatar ?? .noir, size: 30, cornerRadius: 6)
                            Text(user?.shownName ?? "LyCute")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.white)
                            Image(systemName: "chevron.down")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    TopUtilityBarIcons(
                        onOpenDownloads: onOpenDownloads,
                        onOpenNotifications: onOpenNotifications,
                        onOpenAdmin: nil
                    )

                    Button(action: onOpenProfileSettings) {
                        Image(systemName: "line.3.horizontal")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(.white)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)

                // Thẻ Tải xuống (giống ảnh #5)
                Button(action: onOpenDownloads) {
                    HStack(spacing: 14) {
                        Image(systemName: "arrow.down.to.line")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 32)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(l10n.downloads)
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                            Text(store.downloadedMovies.isEmpty
                                 ? l10n.downloadsSubtitle
                                 : "\(store.downloadedMovies.count) \(l10n.downloaded)")
                                .font(.system(size: 13))
                                .foregroundColor(.white.opacity(0.68))
                                .multilineTextAlignment(.leading)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white.opacity(0.75))
                    }
                    .padding(16)
                    .liquidGlassCard(cornerRadius: 14, tint: .white, tintOpacity: 0.07, darkBackdrop: 0.46, shadowRadius: 10)
                }
                .buttonStyle(LiquidGlassPressStyle())
                .padding(.horizontal, 16)

                // Thẻ nhanh Quản trị Admin (chỉ hiện khi đăng nhập bằng Admin)
                if store.isAdmin {
                    Button(action: onOpenAdmin) {
                        HStack(spacing: 14) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.lcRed.opacity(0.22))
                                    .frame(width: 38, height: 38)
                                Image(systemName: "shield.lefthalf.filled")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.lcRed)
                            }
                            VStack(alignment: .leading, spacing: 3) {
                                Text(l10n.adminPanel)
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundColor(.white)
                                Text("\(store.movies.count) \(l10n.manageMovies) • \(store.pendingAccounts.count) \(l10n.pendingApproval)")
                                    .font(.caption)
                                    .foregroundColor(store.pendingAccounts.isEmpty ? .white.opacity(0.68) : .orange)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white.opacity(0.75))
                        }
                        .padding(14)
                        .liquidGlassCard(cornerRadius: 14, tint: .lcRed, tintOpacity: 0.14, darkBackdrop: 0.48, shadowRadius: 10)
                    }
                    .buttonStyle(LiquidGlassPressStyle())
                    .padding(.horizontal, 16)
                }

                // Tiếp tục xem (card giống ảnh #5)
                if !store.continueWatchingMovies.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(l10n.continueWatching)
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

                // Danh sách của tôi (kèm nút Xem tất cả > như ảnh #5)
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text(l10n.myList)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        if !store.myListMovies.isEmpty {
                            Button {
                                showAllMyList = true
                            } label: {
                                HStack(spacing: 3) {
                                    Text(l10n.seeAll)
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 11, weight: .semibold))
                                }
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(.white.opacity(0.85))
                            }
                        }
                    }
                    .padding(.horizontal, 16)

                    if store.myListMovies.isEmpty {
                        Text(store.language == .vi
                             ? "Nhấn '+ Danh sách của tôi' ở bất kỳ phim nào để lưu vào đây."
                             : "Tap '+ My List' on any title to save it here.")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.6))
                            .padding(.horizontal, 16)
                    } else {
                        ScrollView(.horizontal, showsIndicators: false) {
                            LazyHStack(spacing: 10) {
                                ForEach(store.myListMovies) { movie in
                                    Button {
                                        onSelectMovie(movie)
                                    } label: {
                                        PosterView(movie: movie, width: 112, heightRatio: 1.48)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                }

                // Trailer bạn đã xem (như ảnh #5)
                if !store.watchedTrailerMovies.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(l10n.trailersWatched)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)

                        ScrollView(.horizontal, showsIndicators: false) {
                            LazyHStack(spacing: 10) {
                                ForEach(store.watchedTrailerMovies) { movie in
                                    Button {
                                        onSelectMovie(movie)
                                    } label: {
                                        PosterView(movie: movie, width: 112, heightRatio: 1.48, showBadges: false)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                }
            }
            .padding(.bottom, 108)
        }
        .background(Color.lcBackground.ignoresSafeArea())
        .sheet(isPresented: $showAllMyList) {
            NavigationStack {
                MyListView(onSelectMovie: { movie in
                    showAllMyList = false
                    onSelectMovie(movie)
                })
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(l10n.done) { showAllMyList = false }
                    }
                }
            }
        }
    }
}
