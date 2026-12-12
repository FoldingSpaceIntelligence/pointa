import SwiftUI

struct RootView: View {
    @StateObject private var model = HomeViewModel()

    var body: some View {
        NavigationStack {
            HomeView(model: model)
        }
        .tint(Color.pointaOrange)
    }
}

extension Color {
    static let pointaCanvas = Color(red: 0.98, green: 0.97, blue: 0.94)
    static let pointaInk = Color(red: 0.10, green: 0.09, blue: 0.08)
    static let pointaMuted = Color(red: 0.41, green: 0.39, blue: 0.35)
    static let pointaOrange = Color(red: 0.91, green: 0.25, blue: 0.13)
    static let pointaGreen = Color(red: 0.05, green: 0.42, blue: 0.34)
}
