import SwiftUI
import AVKit

struct RecordingsLibraryView: View {
    @EnvironmentObject private var recorderManager: ScreenRecorderManager
    @State private var selectedItem: RecordingItem?

    var body: some View {
        NavigationStack {
            Group {
                if recorderManager.recordings.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "video.slash")
                            .font(.system(size: 44))
                            .foregroundStyle(.secondary)
                        Text("Nuk ka regjistrime")
                            .font(.headline)
                        Text("Regjistrimet tuaja të ekranit do të shfaqen këtu.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                } else {
                } else {
                    List {
                        ForEach(recorderManager.recordings) { item in
                            Button {
                                selectedItem = item
                            } label: {
                                HStack {
                                    Image(systemName: "film.fill")
                                        .foregroundStyle(.red)
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(item.fileName)
                                            .font(.subheadline.weight(.medium))
                                            .lineLimit(1)
                                        Text(String(format: "%.2f MB • %@", item.fileSizeMB, item.createdAt.formatted(date: .abbreviated, time: .shortened)))
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    ShareLink(item: item.url) {
                                        Image(systemName: "square.and.arrow.up")
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                        .onDelete { offsets in
                            for index in offsets {
                                recorderManager.deleteRecording(recorderManager.recordings[index])
                            }
                        }
                    }
                    .refreshable {
                        recorderManager.loadRecordings()
                    }
                }
            }
            .navigationTitle("Regjistrimet")
            .sheet(item: $selectedItem) { item in
                NavigationStack {
                    VideoPlayer(player: AVPlayer(url: item.url))
                        .navigationTitle(item.fileName)
                        .navigationBarTitleDisplayMode(.inline)
                        .ignoresSafeArea(edges: .bottom)
                }
            }
        }
    }
}
