import Combine
import SwiftUI
import TemplateData
import TemplateDomain

@MainActor
final class AppController: ObservableObject {
    @Published var hasCompletedOnboarding: Bool

    let services: TemplateDataServices
    let coordinator: AppCoordinator

    private let onboardingKey = "com.physiomove.onboarding.completed"

    init(configuration: AppConfiguration = .default) {
        self.services = TemplateDataServices(configuration: configuration.templateDataConfiguration)
        self.coordinator = AppCoordinator()
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: onboardingKey)
    }

    func completeOnboarding() {
        hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: onboardingKey)
    }

    func resetOnboarding() {
        hasCompletedOnboarding = false
        UserDefaults.standard.set(false, forKey: onboardingKey)
    }

    func makeSessionEngine(for id: ExerciseID) -> ExerciseSessionEngine? {
        services.makeSessionEngine(for: id)
    }

    var allRegions: [BodyRegion] {
        let available = Set(services.registry.allMetadata().map(\.region))
        return BodyRegion.allCases.filter(available.contains)
    }

    func metadata(for region: BodyRegion) -> [ExerciseMetadata] {
        services.registry.metadata(in: region)
    }
}
