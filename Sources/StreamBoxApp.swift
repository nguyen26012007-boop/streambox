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
    @EnvironmentObject var store: Store

    var body: some View {
        Group {
            if store.currentUser == nil {
                AuthView()
            } else {
                TabView {
                    NavigationStack { HomeView() }
                        .tabItem { Label("Trang chủ", systemImage: "house.fill") }

                    NavigationStack { SearchView() }
                        .tabItem { Label("Tìm kiếm", systemImage: "magnifyingglass") }

                    NavigationStack { MyListView() }
                        .tabItem { Label("Danh sách", systemImage: "plus.rectangle.on.rectangle") }

                    if store.isAdmin {
                        NavigationStack { AdminView() }
                            .tabItem { Label("Quản trị", systemImage: "shield.lefthalf.filled") }
                            .badge(store.pendingAccounts.count)
                    }

                    NavigationStack { AccountView() }
                        .tabItem { Label("Tài khoản", systemImage: "person.crop.circle") }
                }
                .tint(.sbRed)
            }
        }
    }
}
