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
