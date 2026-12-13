import Foundation
import ReplayKit
import Photos
import Combine

@MainActor
final class ScreenRecorderManager: ObservableObject {
    static let shared = ScreenRecorderManager()
    static let appGroupID = "group.com.carstreampro.shared"

    @Published var isRecording = false
    @Published var isMicrophoneEnabled = true
    @Published var elapsedSeconds: Int = 0
    @Published var recordings: [RecordingItem] = []
    @Published var statusMessage: String?

    private let recorder = RPScreenRecorder.shared()
    private var timer: Timer?

    private init() {
        loadRecordings()
    }

    var formattedDuration: String {
        let mins = elapsedSeconds / 60
        let secs = elapsedSeconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }

    func toggleInAppRecording() {
        if isRecording {
            stopInAppRecording()
        } else {
            startInAppRecording()
        }
    }

    func startInAppRecording() {
        guard recorder.isAvailable else {
            statusMessage = "Screen recording nuk është i disponueshëm në këtë pajisje."
            return
        }

        recorder.isMicrophoneEnabled = isMicrophoneEnabled
        recorder.startRecording { [weak self] error in
            Task { @MainActor in
                guard let self else { return }
                if let error {
                    self.statusMessage = "Gabim gjatë nisjes: \(error.localizedDescription)"
                    return
                }
                self.isRecording = true
                self.elapsedSeconds = 0
                self.statusMessage = "Regjistrimi filloi..."
                self.startTimer()
            }
        }
    }

    func stopInAppRecording() {
        let outputURL = Self.newRecordingURL()

        recorder.stopRecording(withOutput: outputURL) { [weak self] error in
            Task { @MainActor in
                guard let self else { return }
                self.stopTimer()
                self.isRecording = false

                if let error {
                    self.statusMessage = "Gabim gjatë ndalimit: \(error.localizedDescription)"
                    return
                }

                self.statusMessage = "Regjistrimi u ruajt me sukses."
                self.saveToPhotoLibrary(url: outputURL)
                self.loadRecordings()
            }
        }
    }

    func loadRecordings() {
        var foundURLs: [URL] = []
        let fileManager = FileManager.default

        if let docsDir = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first {
            let docFiles = (try? fileManager.contentsOfDirectory(at: docsDir, includingPropertiesForKeys: [.creationDateKey, .fileSizeKey])) ?? []
            foundURLs.append(contentsOf: docFiles)
        }

        if let groupDir = fileManager.containerURL(forSecurityApplicationGroupIdentifier: Self.appGroupID) {
            let groupFiles = (try? fileManager.contentsOfDirectory(at: groupDir, includingPropertiesForKeys: [.creationDateKey, .fileSizeKey])) ?? []
            foundURLs.append(contentsOf: groupFiles)
        }

        let mp4Files = foundURLs.filter { $0.pathExtension.lowercased() == "mp4" }

        recordings = mp4Files.compactMap { url in
            let values = try? url.resourceValues(forKeys: [.creationDateKey, .fileSizeKey])
            let date = values?.creationDate ?? Date()
            let sizeBytes = values?.fileSize ?? 0
            let sizeMB = Double(sizeBytes) / (1024.0 * 1024.0)
            return RecordingItem(url: url, createdAt: date, fileSizeMB: sizeMB)
        }
        .sorted { $0.createdAt > $1.createdAt }
    }

    func deleteRecording(_ item: RecordingItem) {
        try? FileManager.default.removeItem(at: item.url)
        loadRecordings()
    }

    private func saveToPhotoLibrary(url: URL) {
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            guard status == .authorized || status == .limited else { return }
            PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: url)
            } completionHandler: { success, error in
                if let error {
                    print("Photos save error: \(error.localizedDescription)")
                } else if success {
                    print("Saved recording to Photos.")
                }
            }
        }
    }

    private static func newRecordingURL() -> URL {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd_HHmmss"
        let name = "CarStream_\(formatter.string(from: Date())).mp4"
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return docs.appendingPathComponent(name)
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.elapsedSeconds += 1
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
}
