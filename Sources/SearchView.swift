import SwiftUI

/// Tab Tìm kiếm — giống ảnh #4: thanh tìm kiếm bo tròn + nút Hủy + danh sách thumbnail ngang & nút Play tròn.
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
        VStack(alignment: .leading, spacing: 14) {
            // Header
            HStack {
                Text(l10n.search)
                    .font(.system(size: 24, weight: .bold))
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

            // Thanh tìm kiếm bo tròn + nút Hủy
            HStack(spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.6))
                    TextField(l10n.searchPlaceholder, text: $query)
                        .foregroundColor(.white)
                        .focused($searchFocused)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    if !query.isEmpty {
                        Button {
                            query = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.white.opacity(0.5))
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 11)
                .liquidGlassCapsule(tint: .white, tintOpacity: 0.08, darkBackdrop: 0.44, shadowRadius: 6)

                if searchFocused || !query.isEmpty {
                    Button(l10n.cancel) {
                        query = ""
                        searchFocused = false
                    }
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.white)
                }
            }
            .padding(.horizontal, 16)

            // Tiêu đề danh sách
            Text(query.trimmingCharacters(in: .whitespaces).isEmpty ? l10n.recommendedTitles : l10n.searchResults)
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 16)

            // Danh sách hàng ngang giống ảnh #4
            ScrollView(showsIndicators: false) {
                if results.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .font(.largeTitle)
                            .foregroundColor(.secondary)
                        Text(l10n.noResults)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 60)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(results) { movie in
                            HStack(spacing: 14) {
                                Button {
                                    onSelectMovie(movie)
                                } label: {
                                    HStack(spacing: 14) {
                                        LandscapeThumbView(
                                            movie: movie,
                                            width: 136,
                                            height: 76,
                                            showRecentlyAdded: movie.isRecentlyAdded
                                        )
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(movie.title)
                                                .font(.system(size: 15, weight: .medium))
                                                .foregroundColor(.white)
                                                .multilineTextAlignment(.leading)
                                                .lineLimit(2)
                                            Text("\(movie.genre) • \(movie.infoSummary(l10n))")
                                                .font(.caption)
                                                .foregroundColor(.white.opacity(0.55))
                                        }
                                        Spacer()
                                    }
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)

                                Button {
                                    onPlayMovie(movie)
                                } label: {
                                    Image(systemName: "play.circle")
                                        .font(.system(size: 32, weight: .light))
                                        .foregroundColor(.white)
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                    .padding(.bottom, 108)
                }
            }
        }
        .background(Color.lcBackground.ignoresSafeArea())
    }
}
