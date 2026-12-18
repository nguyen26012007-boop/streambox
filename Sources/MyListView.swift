import SwiftUI

struct MyListView: View {
    @EnvironmentObject var store: Store
    let onSelectMovie: (Movie) -> Void

    private let columns = [GridItem(.adaptive(minimum: 110), spacing: 10)]

    var body: some View {
        let l10n = store.l10n
        Group {
            if store.myListMovies.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "plus.rectangle.on.rectangle")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    Text(store.language == .vi ? "Danh sách của bạn đang trống" : "Your list is empty")
                        .foregroundColor(.secondary)
                }
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(store.myListMovies) { movie in
                            Button {
                                onSelectMovie(movie)
                            } label: {
                                PosterView(movie: movie, width: 112, heightRatio: 1.48)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding()
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.lcBackground.ignoresSafeArea())
        .navigationTitle(l10n.myList)
    }
}
