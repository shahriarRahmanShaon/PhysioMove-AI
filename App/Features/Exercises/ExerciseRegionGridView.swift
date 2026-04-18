import SwiftUI
import TemplateDomain

struct ExerciseRegionGridView: View {
    @EnvironmentObject private var appController: AppController
    @EnvironmentObject private var coordinator: AppCoordinator

    private let columns = [
        GridItem(.adaptive(minimum: 160, maximum: 240), spacing: 16),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header

                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(appController.allRegions) { region in
                        Button {
                            coordinator.push(.regionDetail(region))
                        } label: {
                            RegionCard(
                                region: region,
                                exerciseCount: appController.metadata(for: region).count
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }

                disclaimer
            }
            .padding()
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("PhysioMove")
#if os(iOS)
        .navigationBarTitleDisplayMode(.large)
#endif
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Pick an area to work on")
                .font(.title2.bold())
            Text("We'll walk you through a short guided check.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var disclaimer: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Non-diagnostic", systemImage: "info.circle")
                .font(.subheadline.bold())
            Text("PhysioMove AI is for general movement awareness only. It does not diagnose or treat any condition.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

private struct RegionCard: View {
    let region: BodyRegion
    let exerciseCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack {
                Circle()
                    .fill(region.tint.opacity(0.18))
                Image(systemName: region.symbolName)
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(region.tint)
            }
            .frame(width: 56, height: 56)

            VStack(alignment: .leading, spacing: 2) {
                Text(region.displayName)
                    .font(.headline)
                Text("\(exerciseCount) exercise\(exerciseCount == 1 ? "" : "s")")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 140, alignment: .topLeading)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(region.tint.opacity(0.2), lineWidth: 1)
        )
    }
}
