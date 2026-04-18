import SwiftUI

struct OnboardingView: View {
    var onFinished: () -> Void

    @State private var pageIndex: Int = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            symbol: "figure.mind.and.body",
            title: "Move with confidence",
            body: "PhysioMove AI helps you check your movement using only your camera — nothing leaves your device."
        ),
        OnboardingPage(
            symbol: "camera.viewfinder",
            title: "Framed, then guided",
            body: "We'll help you stand in frame, then count reps and track range of motion while you exercise."
        ),
        OnboardingPage(
            symbol: "heart.text.square",
            title: "Insight, not diagnosis",
            body: "Findings are general guidance only. PhysioMove AI is not a medical device and doesn't replace clinical care."
        ),
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.08, green: 0.30, blue: 0.58).opacity(0.1),
                    Color(red: 0.16, green: 0.55, blue: 0.62).opacity(0.15),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack {
                TabView(selection: $pageIndex) {
                    ForEach(pages.indices, id: \.self) { i in
                        OnboardingPageView(page: pages[i])
                            .tag(i)
                            .padding(.horizontal, 32)
                    }
                }
#if os(iOS) || os(visionOS)
                .tabViewStyle(.page(indexDisplayMode: .always))
#endif

                VStack(spacing: 12) {
                    if pageIndex == pages.count - 1 {
                        Button {
                            onFinished()
                        } label: {
                            Text("Get started")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(AppTheme.accent, in: RoundedRectangle(cornerRadius: 14))
                                .foregroundStyle(.white)
                        }
                        .buttonStyle(.plain)
                    } else {
                        Button {
                            withAnimation { pageIndex += 1 }
                        } label: {
                            Text("Next")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(AppTheme.accent, in: RoundedRectangle(cornerRadius: 14))
                                .foregroundStyle(.white)
                        }
                        .buttonStyle(.plain)
                    }

                    Button("Skip intro") {
                        onFinished()
                    }
                    .foregroundStyle(.secondary)
                    .font(.subheadline)
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 40)
            }
        }
    }
}

private struct OnboardingPage: Hashable {
    let symbol: String
    let title: String
    let body: String
}

private struct OnboardingPageView: View {
    let page: OnboardingPage

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: page.symbol)
                .font(.system(size: 88))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(AppTheme.accent)
            Text(page.title)
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)
            Text(page.body)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Spacer()
        }
    }
}
