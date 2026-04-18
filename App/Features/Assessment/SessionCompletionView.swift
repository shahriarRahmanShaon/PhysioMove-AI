import SwiftUI
import TemplateDomain

struct SessionCompletionView: View {
    let result: AssessmentResult
    let metadata: ExerciseMetadata
    let onContinue: () -> Void
    let onBackToList: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header

                summaryCards

                if !result.findings.isEmpty {
                    findingsSection
                }

                if !result.suggestions.isEmpty {
                    suggestionsSection
                }

                disclaimer

                Spacer(minLength: 20)
            }
            .padding()
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 10) {
                Button(action: onContinue) {
                    Text("Continue with another set")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(AppTheme.accent, in: RoundedRectangle(cornerRadius: 14))
                        .foregroundStyle(.white)
                }
                .buttonStyle(.plain)

                Button(action: onBackToList) {
                    Text("Back to exercises")
                        .font(.subheadline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.plain)
                .foregroundStyle(AppTheme.accent)
            }
            .padding()
            .background(.ultraThinMaterial)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Session complete", systemImage: "checkmark.seal.fill")
                .foregroundStyle(.green)
                .font(.headline)
            Text(metadata.title)
                .font(.largeTitle.bold())
            Text("Here's a quick look at how that went.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var summaryCards: some View {
        HStack(spacing: 12) {
            SummaryCard(
                title: "Reps",
                value: "\(result.analysis.completedReps)/\(result.analysis.targetReps)",
                tint: metadata.region.tint
            )
            if let rom = result.analysis.rom.metrics.first {
                SummaryCard(
                    title: "ROM",
                    value: "\(Int(rom.rangeDegrees))°",
                    tint: metadata.region.tint
                )
            }
            SummaryCard(
                title: "Level",
                value: result.overallSeverity.displayName,
                tint: severityTint(result.overallSeverity)
            )
        }
    }

    private var findingsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("What we noticed").font(.headline)
            ForEach(result.findings) { finding in
                HStack(alignment: .top, spacing: 12) {
                    Circle()
                        .fill(severityTint(finding.severity))
                        .frame(width: 10, height: 10)
                        .padding(.top, 6)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(finding.title).font(.subheadline.bold())
                        Text(finding.detail)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 14))
            }
        }
    }

    private var suggestionsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Try next").font(.headline)
            ForEach(result.suggestions) { suggestion in
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "sparkles")
                        .foregroundStyle(AppTheme.accent)
                        .font(.system(size: 16, weight: .semibold))
                        .padding(.top, 2)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(suggestion.title).font(.subheadline.bold())
                        Text(suggestion.rationale)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("\(suggestion.recommendedReps)×")
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 14))
            }
        }
    }

    private var disclaimer: some View {
        Text(result.disclaimer)
            .font(.caption2)
            .foregroundStyle(.secondary)
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.yellow.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
    }

    private func severityTint(_ s: SeverityBand) -> Color {
        switch s {
        case .none: return .green
        case .mild: return .yellow
        case .moderate: return .orange
        case .high: return .red
        }
    }
}

private struct SummaryCard: View {
    let title: String
    let value: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title3.bold())
                .foregroundStyle(tint)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 12))
    }
}
