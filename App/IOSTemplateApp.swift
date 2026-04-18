import SwiftUI

@main
struct PhysioMoveApp: App {
    @State private var showSplash = true
    @StateObject private var appController = AppController()

    var body: some Scene {
        WindowGroup {
            ZStack {
                if showSplash {
                    SplashView { showSplash = false }
                        .transition(.opacity)
                } else if !appController.hasCompletedOnboarding {
                    OnboardingView {
                        appController.completeOnboarding()
                    }
                    .transition(.opacity)
                } else {
                    RootCoordinatorView()
                        .environmentObject(appController.coordinator)
                        .environmentObject(appController)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.35), value: showSplash)
            .animation(.easeInOut(duration: 0.25), value: appController.hasCompletedOnboarding)
        }
#if os(macOS)
        .windowResizability(.contentSize)
#endif
    }
}
