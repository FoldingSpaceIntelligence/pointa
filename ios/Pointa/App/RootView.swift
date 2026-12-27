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
        .tint(Color.pointaInk)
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
    // Apple-minimal palette (2026-12): white base, one ink, two greys, coral only for pointing marks.
    static let pointaCanvas = Color.white
    static let pointaCreamDeep = Color(red: 242 / 255, green: 242 / 255, blue: 247 / 255)
    static let pointaInk = Color(red: 28 / 255, green: 28 / 255, blue: 30 / 255)
    static let pointaMuted = Color(red: 110 / 255, green: 110 / 255, blue: 115 / 255)
    static let pointaOrange = Color(red: 255 / 255, green: 77 / 255, blue: 46 / 255)
    static let pointaCoral = Color(red: 255 / 255, green: 77 / 255, blue: 46 / 255)
    /// Semantic "live / ok" green for text; `pointaLive` is the brighter dot fill.
    static let pointaGreen = Color(red: 36 / 255, green: 138 / 255, blue: 61 / 255)
    static let pointaLive = Color(red: 52 / 255, green: 199 / 255, blue: 91 / 255)
    /// Destructive actions only: stop sharing, hang up.
    static let pointaRed = Color(red: 255 / 255, green: 59 / 255, blue: 48 / 255)
    static let pointaLine = Color(red: 229 / 255, green: 229 / 255, blue: 234 / 255)
    /// Primary button colour (ink), named for intent.
    static let pointaPrimary = Color(red: 28 / 255, green: 28 / 255, blue: 30 / 255)
}
