import SwiftUI

struct SearchView: View {
    @State private var query = ""

    private var results: [Movie] {
        let q = query.trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { return MockData.movies }
        return MockData.movies.filter {
            $0.title.localizedCaseInsensitiveContains(q) || $0.genre.localizedCaseInsensitiveContains(q)
        }
    }

    var body: some View {
        List(results) { movie in
            NavigationLink(value: movie) {
                HStack(spacing: 12) {
                    PosterView(movie: movie, width: 60)
                    VStack(alignment: .leading) {
                        Text(movie.title).font(.headline)
                        Text(movie.genre + " • " + String(movie.year)).font(.caption).foregroundColor(.secondary)
                    }
                }
            }
            .listRowBackground(Color.sbBackground)
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Color.sbBackground.ignoresSafeArea())
        .navigationTitle("Tìm kiếm")
        .searchable(text: $query, prompt: "Phim, thể loại…")
        .navigationDestination(for: Movie.self) { DetailView(movie: $0) }
    }
}
