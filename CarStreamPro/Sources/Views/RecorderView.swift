import SwiftUI
import ReplayKit

struct RecorderView: View {
    @EnvironmentObject private var recorderManager: ScreenRecorderManager

    var body: some View {
        NavigationStack {
            List {
                Section("Regjistrimi brenda aplikacionit") {
                    Toggle("Përfshi Mikrofonin", isOn: $recorderManager.isMicrophoneEnabled)
                        .disabled(recorderManager.isRecording)

                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(recorderManager.isRecording ? "Duke regjistruar..." : "Gati për regjistrim")
                                .font(.headline)
                            Text("Kohëzgjatja: \(recorderManager.formattedDuration)")
                                .font(.subheadline.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Button {
                            recorderManager.toggleInAppRecording()
                        } label: {
                            Text(recorderManager.isRecording ? "Ndalo" : "Fillo")
                                .fontWeight(.semibold)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 10)
                                .background(recorderManager.isRecording ? Color.red : Color.blue)
                                .foregroundStyle(.white)
                                .clipShape(Capsule())
                        }
                    }
                    .padding(.vertical, 4)

                    if let message = recorderManager.statusMessage {
                        Text(message)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Regjistrimi i plotë i ekranit (System Broadcast)") {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("System Screen Broadcast")
                                .font(.headline)
                            Text("Regjistron ekranin e plotë të iPhone-it edhe jashtë aplikacionit.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        SystemBroadcastPickerView()
                            .frame(width: 48, height: 48)
                    }
                    .padding(.vertical, 4)
                }

                Section("Statusi i Apple CarPlay") {
                    Label("CarPlay Audio & Now Playing gati", systemImage: "car.fill")
                        .foregroundStyle(.green)
                    Text("Apple lejon vetëm kontrollin e audios dhe listave në CarPlay; videoja bllokohet nga sistemi iOS për siguri gjatë drejtimit.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Screen Recorder")
        }
    }
}

struct SystemBroadcastPickerView: UIViewRepresentable {
    func makeUIView(context: Context) -> RPSystemBroadcastPickerView {
        let picker = RPSystemBroadcastPickerView(frame: CGRect(x: 0, y: 0, width: 48, height: 48))
        picker.preferredExtension = "com.carstreampro.app.BroadcastExtension"
        picker.showsMicrophoneButton = true
        return picker
    }

    func updateUIView(_ uiView: RPSystemBroadcastPickerView, context: Context) {}
}
