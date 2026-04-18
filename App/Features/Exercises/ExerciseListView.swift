import SwiftUI
import TemplateDomain

struct ExerciseListView: View {
    let region: BodyRegion

    @EnvironmentObject private var appController: AppController
    @EnvironmentObject private var coordinator: AppCoordinator

    var body: some View {
        let exercises = appController.metadata(for: region)

        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(exercises) { metadata in
                    Button {
                        coordinator.push(.exerciseDetail(metadata.id))
                    } label: {
                        ExerciseRow(metadata: metadata)
                    }
                    .buttonStyle(.plain)
                }

                if exercises.isEmpty {
                    ContentUnavailableView(
                        "No exercises yet",
                        systemImage: "tray",
                        description: Text("More \(region.displayName.lowercased()) exercises are on the way.")
                    )
                    .padding(.top, 60)
                }
            }
            .padding()
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle(region.displayName)
    }
}

private struct ExerciseRow: View {
    let metadata: ExerciseMetadata

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(metadata.region.tint.opacity(0.18))
                Image(systemName: metadata.symbolName)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(metadata.region.tint)
            }
            .frame(width: 52, height: 52)

            VStack(alignment: .leading, spacing: 4) {
                Text(metadata.title).font(.headline)
                Text(metadata.shortSummary)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(metadata.targetReps)")
                    .font(.title3.bold())
                Text("reps")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Image(systemName: "chevron.right")
                .foregroundStyle(.tertiary)
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
