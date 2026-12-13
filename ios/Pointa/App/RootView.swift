import SwiftUI

enum AppRoute: Hashable {
    case learner
    case teacher
    case pointerLens
    case call
    case help
}

struct RootView: View {
    @StateObject private var model = HomeViewModel()
    @State private var path: [AppRoute] = []
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        NavigationStack(path: $path) {
            HomeView(model: model, navigate: navigate)
                .navigationDestination(for: AppRoute.self) { route in
                    switch route {
                    case .learner:
                        LearnerRoomView(model: model)
                    case .teacher:
                        TeacherKeypadView(model: model, navigate: navigate)
                    case .pointerLens:
                        PointerLensLabView()
                    case .call:
                        SessionCallView(model: model, onReturnHome: returnHome)
                    case .help:
                        HelpView()
                    }
                }
        }
        .tint(Color.pointaOrange)
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .active:
                model.appDidBecomeActive()
            case .background:
                model.appDidEnterBackground()
            default:
                break
            }
        }
    }

    private func navigate(to route: AppRoute) {
        path.append(route)
    }

    private func returnHome() {
        path.removeAll()
    }
}

extension Color {
    static let pointaCanvas = Color(red: 251 / 255, green: 249 / 255, blue: 244 / 255)
    static let pointaCreamDeep = Color(red: 241 / 255, green: 237 / 255, blue: 227 / 255)
    static let pointaInk = Color(red: 26 / 255, green: 25 / 255, blue: 23 / 255)
    static let pointaMuted = Color(red: 121 / 255, green: 113 / 255, blue: 98 / 255)
    static let pointaOrange = Color(red: 255 / 255, green: 77 / 255, blue: 46 / 255)
    static let pointaCoral = Color(red: 255 / 255, green: 77 / 255, blue: 46 / 255)
    static let pointaGreen = Color(red: 14 / 255, green: 107 / 255, blue: 79 / 255)
    static let pointaLine = Color(red: 230 / 255, green: 225 / 255, blue: 214 / 255)
}
