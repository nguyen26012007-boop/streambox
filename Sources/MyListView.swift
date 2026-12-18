import SwiftUI

struct MyListView: View {
    @EnvironmentObject var store: Store
    private let columns = [GridItem(.adaptive(minimum: 110), spacing: 10)]

    private var movies: [Movie] { store.movies(from: MockData.movies, ids: store.myList) }

    var body: some View {
        Group {
            if movies.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "plus.rectangle.on.rectangle").font(.largeTitle)
                    Text("Danh sách của bạn đang trống").foregroundColor(.secondary)
                }
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(movies) { movie in
                            NavigationLink(value: movie) { PosterView(movie: movie, width: 110) }
                                .buttonStyle(.plain)
                        }
                    }
                    .padding()
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.sbBackground.ignoresSafeArea())
        .navigationTitle("Danh sách của tôi")
        .navigationDestination(for: Movie.self) { DetailView(movie: $0) }
    }
}
