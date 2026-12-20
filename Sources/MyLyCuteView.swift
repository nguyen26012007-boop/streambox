import SwiftUI

/// Tab LyCute của tôi — chuẩn 100% bố cục "My Netflix" trên iOS:
/// Nền đen thuần #000000, Avatar lớn căn giữa + Tên hồ sơ ⌄, mục Thông báo (huy hiệu đỏ),
/// mục Tệp tải xuống (huy hiệu xanh dương), Quản trị Admin (nếu là Admin), Tiếp tục xem, Danh sách của tôi, Trailer đã xem.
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

        ZStack {
            Color.black.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 22) {
                    // Top bar: "LyCute của tôi" + Cast + Hamburger
                    HStack {
                        Text(l10n.myLyCute)
                            .font(.lcBold(22))
                            .tracking(-0.3)
                            .foregroundColor(.white)

                        Spacer()

                        HStack(spacing: 18) {
                            Image(systemName: "airplayvideo")
                                .font(.system(size: 19))
                                .foregroundColor(.white)

                            Button(action: onOpenProfileSettings) {
                                Image(systemName: "line.3.horizontal")
                                    .font(.system(size: 21, weight: .medium))
                                    .foregroundColor(.white)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                    // Centered Netflix Profile Avatar + Name ⌄
                    Button(action: onOpenProfileSettings) {
                        VStack(spacing: 10) {
                            ProfileAvatarView(preset: user?.avatar ?? .noir, size: 78, cornerRadius: 8)
                            HStack(spacing: 5) {
                                Text(user?.shownName ?? "LyCute")
                                    .font(.lcBold(19))
                                    .foregroundColor(.white)
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 4)

                    // Các mục danh sách phẳng chuẩn "My Netflix"
                    VStack(spacing: 0) {
                        // 1. Thông báo (biểu tượng chuông tròn đỏ chuẩn Netflix)
                        Button(action: onOpenNotifications) {
                            HStack(spacing: 14) {
                                ZStack(alignment: .topTrailing) {
                                    Circle()
                                        .fill(Color.lcRed)
                                        .frame(width: 44, height: 44)
                                    Image(systemName: "bell.fill")
                                        .font(.system(size: 19))
                                        .foregroundColor(.white)
                                        .frame(width: 44, height: 44)
                                    if store.isAdmin && !store.pendingAccounts.isEmpty {
                                        Text("\(store.pendingAccounts.count)")
                                            .font(.lcBold(10))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 5)
                                            .padding(.vertical, 1)
                                            .background(Color.black)
                                            .clipShape(Capsule())
                                            .overlay(Capsule().stroke(Color.lcRed, lineWidth: 1.5))
                                            .offset(x: 4, y: -3)
                                    }
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(l10n.notifications)
                                        .font(.lcBold(16))
                                        .foregroundColor(.white)
                                    Text(store.isAdmin && !store.pendingAccounts.isEmpty
                                         ? "\(store.pendingAccounts.count) \(l10n.pendingApproval)"
                                         : l10n.newOnLyCute)
                                        .font(.lcRegular(12.5))
                                        .foregroundColor(Color.lcMuted)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(Color.lcMuted)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        // 2. Tệp tải xuống (biểu tượng mũi tên tròn xanh dương chuẩn Netflix)
                        Button(action: onOpenDownloads) {
                            HStack(spacing: 14) {
                                ZStack {
                                    Circle()
                                        .fill(Color(hex: "2B6EF2"))
                                        .frame(width: 44, height: 44)
                                    Image(systemName: "arrow.down.to.line")
                                        .font(.system(size: 19, weight: .bold))
                                        .foregroundColor(.white)
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(l10n.downloads)
                                        .font(.lcBold(16))
                                        .foregroundColor(.white)
                                    Text(store.downloadedMovies.isEmpty
                                         ? l10n.downloadsSubtitle
                                         : "\(store.downloadedMovies.count) \(l10n.downloaded)")
                                        .font(.lcRegular(12.5))
                                        .foregroundColor(Color.lcMuted)
                                        .lineLimit(1)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(Color.lcMuted)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        // 3. Quản trị Admin (chỉ hiện khi đăng nhập Admin)
                        if store.isAdmin {
                            Button(action: onOpenAdmin) {
                                HStack(spacing: 14) {
                                    ZStack {
                                        Circle()
                                            .fill(Color(hex: "262626"))
                                            .frame(width: 44, height: 44)
                                        Image(systemName: "shield.lefthalf.filled")
                                            .font(.system(size: 19, weight: .semibold))
                                            .foregroundColor(.lcRed)
                                    }
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(l10n.adminPanel)
                                            .font(.lcBold(16))
                                            .foregroundColor(.white)
                                        Text("\(store.movies.count) \(l10n.manageMovies) • \(store.pendingAccounts.count) \(l10n.pendingApproval)")
                                            .font(.lcRegular(12.5))
                                            .foregroundColor(store.pendingAccounts.isEmpty ? Color.lcMuted : .orange)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(Color.lcMuted)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    // Tiếp tục xem
                    if !store.continueWatchingMovies.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(l10n.continueWatching)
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

                    // Danh sách của tôi
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(l10n.myList)
                                .font(.lcBold(18))
                                .tracking(-0.2)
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
                                    .font(.lcMedium(13.5))
                                    .foregroundColor(.white.opacity(0.85))
                                }
                            }
                        }
                        .padding(.horizontal, 16)

                        if store.myListMovies.isEmpty {
                            Text(store.language == .vi
                                 ? "Nhấn '+ Danh sách của tôi' ở bất kỳ phim nào để lưu vào đây."
                                 : "Tap '+ My List' on any title to save it here.")
                                .font(.lcRegular(13))
                                .foregroundColor(Color.lcMuted)
                                .padding(.horizontal, 16)
                        } else {
                            ScrollView(.horizontal, showsIndicators: false) {
                                LazyHStack(spacing: 8) {
                                    ForEach(store.myListMovies) { movie in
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

                    // Trailer bạn đã xem
                    if !store.watchedTrailerMovies.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(l10n.trailersWatched)
                                .font(.lcBold(18))
                                .tracking(-0.2)
                                .foregroundColor(.white)
                                .padding(.horizontal, 16)

                            ScrollView(.horizontal, showsIndicators: false) {
                                LazyHStack(spacing: 8) {
                                    ForEach(store.watchedTrailerMovies) { movie in
                                        Button {
                                            onSelectMovie(movie)
                                        } label: {
                                            PosterView(movie: movie, width: 110, heightRatio: 1.46, showBadges: false, cornerRadius: 4)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .padding(.horizontal, 16)
                            }
                        }
                    }
                }
                .padding(.bottom, 96)
            }
        }
        .sheet(isPresented: $showAllMyList) {
            NavigationStack {
                MyListView(onSelectMovie: { movie in
                    showAllMyList = false
                    onSelectMovie(movie)
                })
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(l10n.done) { showAllMyList = false }
                            .foregroundColor(.white)
                    }
                }
            }
        }
    }
}
