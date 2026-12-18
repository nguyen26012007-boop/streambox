import SwiftUI

@main
struct StreamBoxApp: App {
    @StateObject private var store = Store()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
    }
}

struct RootView: View {
    var body: some View {
        TabView {
            NavigationStack { HomeView() }
                .tabItem { Label("Trang chủ", systemImage: "house.fill") }
            NavigationStack { SearchView() }
                .tabItem { Label("Tìm kiếm", systemImage: "magnifyingglass") }
            NavigationStack { MyListView() }
                .tabItem { Label("Danh sách", systemImage: "plus.rectangle.on.rectangle") }
        }
        .tint(.sbRed)
    }
}
