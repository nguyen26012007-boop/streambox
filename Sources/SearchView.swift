import SwiftUI

/// Tab Tìm kiếm chuẩn Netflix iOS 100%:
/// Nền đen thuần #000000, thanh tìm kiếm chữ nhật bo 6pt (#2B2B2B),
/// Danh sách phim phẳng trực tiếp trên nền đen (thumbnail 16:9 góc 4pt + tiêu đề + nút Play vòng tròn trắng).
struct SearchView: View {
    @EnvironmentObject var store: Store
    let onSelectMovie: (Movie) -> Void
    let onPlayMovie: (Movie) -> Void
    let onOpenDownloads: () -> Void
    let onOpenNotifications: () -> Void
    let onOpenAdmin: () -> Void

    @State private var query = ""
    @FocusState private var searchFocused: Bool

    private var results: [Movie] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return store.movies }
        return store.movies.filter {
            $0.title.localizedCaseInsensitiveContains(q)
                || $0.genre.localizedCaseInsensitiveContains(q)
                || $0.overview.localizedCaseInsensitiveContains(q)
                || $0.cast.localizedCaseInsensitiveContains(q)
        }
    }

    var body: some View {
        let l10n = store.l10n
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 14) {
                // Header
                HStack {
                    Text(l10n.search)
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

                // Thanh tìm kiếm chuẩn Netflix (#2B2B2B, bo góc 6pt)
                HStack(spacing: 10) {
                    HStack(spacing: 9) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 16))
                            .foregroundColor(Color.lcMuted)
                        TextField(l10n.searchPlaceholder, text: $query)
                            .font(.lcRegular(14.5))
                            .foregroundColor(.white)
                            .focused($searchFocused)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                        if !query.isEmpty {
                            Button {
                                query = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(Color.lcMuted)
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    .frame(height: 40)
                    .background(Color(hex: "2B2B2B"))
                    .cornerRadius(6)

                    if searchFocused || !query.isEmpty {
                        Button(l10n.cancel) {
                            query = ""
                            searchFocused = false
                        }
                        .font(.lcMedium(14))
                        .foregroundColor(.white)
                    }
                }
                .padding(.horizontal, 16)

                // Tiêu đề danh sách
                Text(query.trimmingCharacters(in: .whitespaces).isEmpty ? l10n.recommendedTitles : l10n.searchResults)
                    .font(.lcBold(17.5))
                    .tracking(-0.2)
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.top, 2)

                // Danh sách phẳng tràn viền chuẩn Netflix
                ScrollView(showsIndicators: false) {
                    if results.isEmpty {
                        VStack(spacing: 10) {
                            Image(systemName: "magnifyingglass")
                                .font(.largeTitle)
                                .foregroundColor(Color.lcMuted)
                            Text(l10n.noResults)
                                .font(.lcRegular(14.5))
                                .foregroundColor(Color.lcMuted)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 60)
                    } else {
                        LazyVStack(spacing: 12) {
                            ForEach(results) { movie in
                                HStack(spacing: 12) {
                                    Button {
                                        onSelectMovie(movie)
                                    } label: {
                                        HStack(spacing: 12) {
                                            LandscapeThumbView(
                                                movie: movie,
                                                width: 138,
                                                height: 78,
                                                showRecentlyAdded: movie.isRecentlyAdded
                                            )
                                            VStack(alignment: .leading, spacing: 3) {
                                                Text(movie.title)
                                                    .font(.lcSemiBold(14.5))
                                                    .foregroundColor(.white)
                                                    .multilineTextAlignment(.leading)
                                                    .lineLimit(2)
                                                Text(movie.genre)
                                                    .font(.lcRegular(12))
                                                    .foregroundColor(Color.lcMuted)
                                            }
                                            Spacer()
                                        }
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)

                                    Button {
                                        onPlayMovie(movie)
                                    } label: {
                                        ZStack {
                                            Circle()
                                                .stroke(Color.white, lineWidth: 1.5)
                                                .frame(width: 34, height: 34)
                                            Image(systemName: "play.fill")
                                                .font(.system(size: 13))
                                                .foregroundColor(.white)
                                                .offset(x: 1)
                                        }
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(.horizontal, 16)
                            }
                        }
                        .padding(.bottom, 96)
                    }
                }
            }
        }
    }
}
