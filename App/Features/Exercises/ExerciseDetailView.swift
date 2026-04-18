import SwiftUI
import TemplateDomain

struct ExerciseDetailView: View {
    let metadata: ExerciseMetadata

    @EnvironmentObject private var coordinator: AppCoordinator

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                hero

                VStack(alignment: .leading, spacing: 10) {
                    Text("About this movement").font(.headline)
                    Text(metadata.longDescription)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 12) {
                    InfoChip(symbol: "repeat", title: "\(metadata.targetReps) reps", caption: "Target")
                    InfoChip(symbol: "camera", title: cameraLabel, caption: "Camera")
                    InfoChip(symbol: metadata.region.symbolName, title: metadata.region.displayName, caption: "Region")
                }

                if !metadata.contraindications.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Skip if…", systemImage: "exclamationmark.triangle")
                            .font(.subheadline.bold())
                        ForEach(metadata.contraindications, id: \.self) { item in
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "circle.fill")
                                    .font(.system(size: 6))
                                    .foregroundStyle(.secondary)
                                    .padding(.top, 7)
                                Text(item)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.yellow.opacity(0.1), in: RoundedRectangle(cornerRadius: 14))
                }

                Spacer(minLength: 40)
            }
            .padding()
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle(metadata.title)
        .safeAreaInset(edge: .bottom) {
            Button {
                coordinator.push(.tutorial(metadata.id))
            } label: {
                Text("Watch tutorial")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(AppTheme.accent, in: RoundedRectangle(cornerRadius: 14))
                    .foregroundStyle(.white)
            }
            .buttonStyle(.plain)
            .padding()
            .background(.ultraThinMaterial)
        }
    }

    private var cameraLabel: String {
        switch metadata.camera {
        case .frontSelf: return "Front"
        case .backRear: return "Rear"
        case .side: return "Side"
        }
    }

    private var hero: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(metadata.region.tint.opacity(0.18))
            VStack(spacing: 10) {
                Image(systemName: metadata.symbolName)
                    .font(.system(size: 60))
                    .foregroundStyle(metadata.region.tint)
                Text(metadata.shortSummary)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding(.vertical, 28)
        }
        .frame(height: 200)
    }
}

private struct InfoChip: View {
    let symbol: String
    let title: String
    let caption: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .semibold))
            Text(title).font(.subheadline.bold())
            Text(caption)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
