import SwiftUI
import TemplateData
import TemplateDomain

struct RootCoordinatorView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @EnvironmentObject private var appController: AppController

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            ExerciseRegionGridView()
                .navigationDestination(for: AppRoute.self) { route in
                    destination(for: route)
                }
        }
    }

    @ViewBuilder
    private func destination(for route: AppRoute) -> some View {
        switch route {
        case .regionGrid:
            ExerciseRegionGridView()

        case .regionDetail(let region):
            ExerciseListView(region: region)

        case .exerciseDetail(let id):
            if let metadata = appController.services.registry.metadata(for: id) {
                ExerciseDetailView(metadata: metadata)
            } else {
                MissingExerciseView(id: id)
            }

        case .tutorial(let id):
            if let metadata = appController.services.registry.metadata(for: id) {
                TutorialPlayerView(metadata: metadata)
            } else {
                MissingExerciseView(id: id)
            }

        case .setup(let id):
            if let metadata = appController.services.registry.metadata(for: id) {
                CameraSetupView(metadata: metadata)
            } else {
                MissingExerciseView(id: id)
            }

        case .session(let id):
            if let metadata = appController.services.registry.metadata(for: id) {
                AssessmentSessionView(metadata: metadata)
            } else {
                MissingExerciseView(id: id)
            }

        case .summary:
            // Summary is pushed as a destination internally by the session view.
            EmptyView()
        }
    }
}

private struct MissingExerciseView: View {
    let id: ExerciseID

    var body: some View {
        ContentUnavailableView(
            "Exercise not available",
            systemImage: "exclamationmark.triangle",
            description: Text("\(id.rawValue) isn't registered.")
        )
    }
}
