import SwiftUI

struct SearchView: View {
    @EnvironmentObject var store: Store
    @State private var query = ""
    @State private var typeFilter: MovieType? = nil

    private var results: [Movie] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return store.movies.filter { movie in
            let matchesType = (typeFilter == nil || movie.type == typeFilter)
            let matchesQuery = q.isEmpty
                || movie.title.localizedCaseInsensitiveContains(q)
                || movie.genre.localizedCaseInsensitiveContains(q)
                || movie.overview.localizedCaseInsensitiveContains(q)
            return matchesType && matchesQuery
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                filterChip(title: "Tất cả", active: typeFilter == nil) { typeFilter = nil }
                filterChip(title: "Phim dài", active: typeFilter == .single) { typeFilter = .single }
                filterChip(title: "Phim tập", active: typeFilter == .series) { typeFilter = .series }
                Spacer()
            }
            .padding(.horizontal)
            .padding(.vertical, 8)

            List(results) { movie in
                NavigationLink(value: movie.id) {
                    HStack(spacing: 12) {
                        PosterView(movie: movie, width: 60, showBadge: false)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(movie.title).font(.headline)
                            Text("\(movie.type.shortBadge) • \(movie.genre) • \(String(movie.year))")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(movie.infoSummary)
                                .font(.caption2)
                                .foregroundColor(.sbRed)
                        }
                    }
                }
                .listRowBackground(Color.sbBackground)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
        .background(Color.sbBackground.ignoresSafeArea())
        .navigationTitle("Tìm kiếm")
        .searchable(text: $query, prompt: "Tên phim, thể loại, nội dung…")
        .navigationDestination(for: UUID.self) { DetailView(movieId: $0) }
    }

    private func filterChip(title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.caption.bold())
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(active ? Color.sbRed : Color.sbSurface)
                .foregroundColor(.white)
                .cornerRadius(16)
        }
        .buttonStyle(.plain)
    }
}
