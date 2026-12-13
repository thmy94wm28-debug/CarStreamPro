import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var recorderManager: ScreenRecorderManager

    var body: some View {
        TabView {
            StreamBrowserView()
                .tabItem {
                    Label("Stream Hub", systemImage: "play.tv.fill")
                }

            RecorderView()
                .tabItem {
                    Label("Screen Record", systemImage: "record.circle")
                }

            RecordingsLibraryView()
                .tabItem {
                    Label("Bibloteka", systemImage: "folder.fill")
                }
        }
        .tint(.red)
    }
}
