import SwiftUI

struct TimelineView: View {
    @EnvironmentObject var model: NovelEngineModel
    @EnvironmentObject private var router: TabRouter
    @EnvironmentObject var audioManager: AudioPlayerManager
    @StateObject private var viewModel = TimelineViewModel()

    private var hasChapters: Bool {
        !model.engine.getNovel().chapters.isEmpty
    }

    var body: some View {
        VStack(spacing: 0) {
            ImmersiveTitleBar(
                title: "Timeline",
                backgroundImage: Image("titlebar"),
                trailingSystemImage: audioManager.isMuted ? "speaker.slash.fill" : "speaker.wave.1.fill"
            ) {
                if audioManager.isMuted {
                    audioManager.unmute()
                } else {
                    audioManager.mute()
                }
            }

            if hasChapters {
                TimelineGraph(viewModel: viewModel) { chapterId in
                    model.engine.setCursor(chapterName: chapterId, lineCount: 0)
                    model.session.reset()
                    router.selected = 0
                }
                .background(
                    Image("collection_bg")
                        .resizable()
                        .scaledToFill()
                )
            } else {
                VStack(spacing: 16) {
                    Image(systemName: "exclamationmark.triangle")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                        .foregroundColor(.gray)

                    Text("No chapter data available")
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.8))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(
                    Image("collection_bg")
                        .resizable()
                        .scaledToFill()
                )
            }
        }
        .onAppear {
            let novel = model.engine.getNovel()
            viewModel.generateTimeline(from: novel)
        }
    }
}

#Preview {
    TimelineView()
        .environmentObject(NovelEngineModel())
}
