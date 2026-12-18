import SwiftUI

struct MyListView: View {
    @EnvironmentObject var store: Store
    private let columns = [GridItem(.adaptive(minimum: 110), spacing: 10)]

    var body: some View {
        Group {
            if store.myListMovies.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "plus.rectangle.on.rectangle")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    Text("Danh sách của bạn đang trống")
                        .foregroundColor(.secondary)
                }
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(store.myListMovies) { movie in
                            NavigationLink(value: movie.id) {
                                PosterView(movie: movie, width: 110)
                            }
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
        .navigationDestination(for: UUID.self) { DetailView(movieId: $0) }
    }
}
