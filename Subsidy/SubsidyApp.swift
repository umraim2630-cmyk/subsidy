import SwiftUI

@main
struct SubsidyApp: App {
    @State private var model = AppModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
        }
    }
}

struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        Group {
            if model.profile == nil {
                OnboardingView()
                    .transition(.move(edge: .leading).combined(with: .opacity))
            } else {
                MainTabView()
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
        .animation(.spring(duration: 0.5), value: model.profile == nil)
    }
}
