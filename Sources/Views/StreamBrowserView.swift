import SwiftUI

struct StreamBrowserView: View {
    @EnvironmentObject private var recorderManager: ScreenRecorderManager
    @StateObject private var browserStore = WebBrowserStore()
    @State private var selectedPlatform: MediaPlatform = .youtube

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                platformSelectorBar
                browserControlsBar

                if browserStore.isLoading {
                    ProgressView()
                        .progressViewStyle(.linear)
                        .tint(selectedPlatform.accentColor)
                }

                StreamWebView(initialURL: selectedPlatform.homeURL, store: browserStore)
                    .ignoresSafeArea(edges: .bottom)
            }
            .navigationTitle("CarStreamPro")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        recorderManager.toggleInAppRecording()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: recorderManager.isRecording ? "stop.circle.fill" : "record.circle")
                                .foregroundStyle(recorderManager.isRecording ? .red : .primary)
                            if recorderManager.isRecording {
                                Text(recorderManager.formattedDuration)
                                    .font(.caption.monospacedDigit())
                                    .foregroundStyle(.red)
                            }
                        }
                    }
                }
            }
        }
    }

    private var platformSelectorBar: some View {
        HStack(spacing: 10) {
            ForEach(MediaPlatform.allCases) { platform in
                Button {
                    selectedPlatform = platform
                    browserStore.load(url: platform.homeURL)
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: platform.systemIcon)
                        Text(platform.rawValue)
                            .fontWeight(.semibold)
                    }
                    .font(.subheadline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(selectedPlatform == platform ? platform.accentColor : Color(.secondarySystemBackground))
                    )
                    .foregroundStyle(selectedPlatform == platform ? .white : .primary)
                }
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }

    private var browserControlsBar: some View {
        HStack(spacing: 20) {
            Button { browserStore.goBack() } label: {
                Image(systemName: "chevron.left")
            }
            .disabled(!browserStore.canGoBack)

            Button { browserStore.goForward() } label: {
                Image(systemName: "chevron.right")
            }
            .disabled(!browserStore.canGoForward)

            Spacer()

            Text(browserStore.pageTitle.isEmpty ? selectedPlatform.rawValue : browserStore.pageTitle)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)

            Spacer()

            Button { browserStore.reload() } label: {
                Image(systemName: "arrow.clockwise")
            }
        }
        .padding(.horizontal)
        .padding(.bottom, 8)
    }
}
