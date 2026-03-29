import SwiftUI

struct ClearDataButton: View {
    @State private var showConfirmation = false
    var clearAction: () -> Void
    
    var body: some View {
        Button(action: {
            showConfirmation = true
        }) {
            HStack {
                Image(systemName: "trash")
                    .foregroundColor(.red)
                Text("Reset current demo")
                    .foregroundColor(.red)
                    .font(.headline)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.black.opacity(0.7))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.red, lineWidth: 1.5)
            )
            .cornerRadius(10)
            .padding()
        }
        .buttonStyle(PlainButtonStyle())
        .confirmationDialog("Restore the selected demo to its bundled state?", isPresented: $showConfirmation, titleVisibility: .visible) {
            Button("Restore demo", role: .destructive) {
                clearAction()
            }
            Button("Cancel", role: .cancel) {}
        }
    }
}

struct DemoSelectorView: View {
    @EnvironmentObject private var model: NovelEngineModel

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Bundled demos")
                .font(.title2)
                .foregroundColor(.white)
                .padding(.bottom, 8)

            ForEach(DemoNovelDescriptor.all) { demo in
                Button(action: {
                    model.selectDemo(demo)
                }) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(demo.title)
                                .font(.headline)
                                .foregroundColor(model.selectedDemo == demo ? .orange.opacity(0.8) : .white)
                            Spacer()
                            if model.selectedDemo == demo {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.orange.opacity(0.8))
                            }
                        }

                        Text(demo.subtitle)
                            .font(.subheadline)
                            .foregroundColor(.gray)
                        Spacer()
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(model.selectedDemo == demo ? .orange.opacity(0.8) : Color.gray.opacity(0.4), lineWidth: 1)
                            .background(
                                model.selectedDemo == demo
                                ? .orange.opacity(0.18)
                                : Color.black.opacity(0.25)
                            )
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding()
        .background(Color.black.opacity(0.4))
        .cornerRadius(16)
        .padding()
    }
}

struct SettingsView: View {
    @EnvironmentObject var audioManager: AudioPlayerManager
    @EnvironmentObject private var model: NovelEngineModel
    let uid: String
    let syncService: RemoteSyncService

    var body: some View {
        VStack(spacing: 0) {
            ImmersiveTitleBar(
                title: "Settings",
                backgroundImage: Image("titlebar"),
                trailingSystemImage: audioManager.isMuted ? "speaker.slash.fill" : "speaker.wave.1.fill"
            ) {
                if audioManager.isMuted {
                    audioManager.unmute()
                } else {
                    audioManager.mute()
                }
            }
            
            ScrollView(.vertical) {
                VStack(spacing: 20) {
                    VStack(spacing: 8) {
                        Text("NovelEngine")
                            .font(.largeTitle.weight(.bold))
                            .foregroundColor(.white)

                        Text(model.engine.getTitle())
                            .font(.headline)
                            .foregroundColor(.orange.opacity(0.85))

                        Text("Select a bundled sample, inspect the generated timeline, and resume progress from local or cloud cache.")
                            .font(.subheadline)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal)
                    DemoSelectorView()
                    Text("User ID: " + uid)
                        .foregroundColor(.gray)
                    ClearDataButton {
                        Task {
                            model.restoreBundledDemo()
                            do {
                                try await syncService.deleteRemoteCache(uid: uid)
                                print("Remote cache cleared")
                            } catch {
                                print("Failed to clear remote cache: \(error)")
                            }
                        }
                    }
                }
                .padding(.vertical)
            }
            .background(
                Image("collection_bg")
                    .resizable()
                    .scaledToFill()
            )

        }
    }
}


#Preview {
    CollectionsView()
}
