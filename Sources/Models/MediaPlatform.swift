import SwiftUI

enum MediaPlatform: String, CaseIterable, Identifiable, Codable {
    case youtube = "YouTube"
    case twitch = "Twitch"
    case tiktok = "TikTok"

    var id: String { rawValue }

    var homeURL: URL {
        switch self {
        case .youtube:
            return URL(string: "https://m.youtube.com")!
        case .twitch:
            return URL(string: "https://m.twitch.tv")!
        case .tiktok:
            return URL(string: "https://www.tiktok.com")!
        }
    }

    var systemIcon: String {
        switch self {
        case .youtube:
            return "play.rectangle.fill"
        case .twitch:
            return "tv.fill"
        case .tiktok:
            return "music.note.tv.fill"
        }
    }

    var accentColor: Color {
        switch self {
        case .youtube:
            return Color.red
        case .twitch:
            return Color.purple
        case .tiktok:
            return Color.pink
        }
    }
}

struct RecordingItem: Identifiable, Hashable {
    let id = UUID()
    let url: URL
    let createdAt: Date
    let fileSizeMB: Double

    var fileName: String {
        url.lastPathComponent
    }
}
