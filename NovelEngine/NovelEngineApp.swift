import SwiftUI
import SwiftData
import Firebase
import FirebaseAuth
import FirebaseFirestore
import Combine

class NovelEngineModel: ObservableObject {
    private static let selectedDemoKey = "selectedDemoID"

    @Published var engine: NovelEngine = NovelEngine()
    @Published var nodes: [TimelineNode] = []
    @Published var session = ChatSession()
    @Published var selectedDemo: DemoNovelDescriptor

    @Published var userID: String?
    private let remote = RemoteSyncService()
    private var syncTask: Task<Void, Never>?
    private var cancellable: AnyCancellable?

    private var engineFileName: String {
        "\(selectedDemo.id)_novel_save.json"
    }

    private var sessionFileName: String {
        "\(selectedDemo.id)_session_save.json"
    }

    init() {
        selectedDemo = DemoNovelDescriptor.resolve(
            id: UserDefaults.standard.string(forKey: Self.selectedDemoKey)
        )

        cancellable = AuthManager.shared.$uid
            .sink { [weak self] uid in
                guard let self, let uid else { return }
                self.syncTask?.cancel()
                self.syncTask = Task { await self.syncWithCloud(uid: uid) }
            }

        loadNovel()
        loadSession()
    }

    private func syncWithCloud(uid: String) async {
        do {
            let localEngineURL = localURL(for: engineFileName)
            let localSessionURL = localURL(for: sessionFileName)

            let localDate = try? FileManager.default
                .attributesOfItem(atPath: localEngineURL.path)[.modificationDate] as? Date

            if let remoteSnap = try await remote.fetch(uid: uid) {
                if localDate == nil || remoteSnap.updatedAt > localDate! {
                    try remoteSnap.engine.write(to: localEngineURL, options: .atomic)
                    try remoteSnap.session.write(to: localSessionURL, options: .atomic)
                    self.loadNovel()
                    self.loadSession()
                }
            }

            try persistCurrentStateLocally()
            try await remote.push(uid: uid,
                                  engineData: Data(contentsOf: localEngineURL),
                                  sessionData: Data(contentsOf: localSessionURL))
        } catch {
            print("Cloud sync error:", error)
        }
    }

    private func localURL(for file: String) -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            .appendingPathComponent(file)
    }

    private func persistCurrentStateLocally() throws {
        let engineURL = localURL(for: engineFileName)
        engine.save(to: engineURL.path)

        let sessionURL = localURL(for: sessionFileName)
        let data = try JSONEncoder().encode(session.persistableCopy())
        try data.write(to: sessionURL, options: .atomic)
    }

    func saveProgress() {
        do {
            try persistCurrentStateLocally()
        } catch {
            print("Failed to save progress:", error)
        }

        if let uid = AuthManager.shared.uid {
            Task {
                do {
                    let eURL = localURL(for: engineFileName)
                    let sURL = localURL(for: sessionFileName)
                    try await remote.push(uid: uid,
                                          engineData: Data(contentsOf: eURL),
                                          sessionData: Data(contentsOf: sURL))
                } catch { print("Push failed:", error) }
            }
        }
    }

    func loadNovel() {
        let engineURL = localURL(for: engineFileName)
        if FileManager.default.fileExists(atPath: engineURL.path) {
            engine.loadNovel(from: engineURL.path)
        } else if let bundlePath = Bundle.main.path(forResource: selectedDemo.resourceName, ofType: "json") {
            engine.loadNovel(from: bundlePath)
        }
    }

    func loadSession() {
        let sessionURL = localURL(for: sessionFileName)
        guard FileManager.default.fileExists(atPath: sessionURL.path) else {
            session.reset()
            return
        }
        do {
            let data = try Data(contentsOf: sessionURL)
            let decoded = try JSONDecoder().decode(ChatSession.self, from: data)
            self.session = decoded
        } catch {
            print("Failed to load session:", error)
        }
    }

    func selectDemo(_ demo: DemoNovelDescriptor) {
        guard demo != selectedDemo else { return }
        saveProgress()
        UserDefaults.standard.set(demo.id, forKey: Self.selectedDemoKey)
        selectedDemo = demo
        session.reset()
        loadNovel()
        loadSession()
    }

    func restoreBundledDemo() {
        session.reset()
        try? FileManager.default.removeItem(at: localURL(for: engineFileName))
        try? FileManager.default.removeItem(at: localURL(for: sessionFileName))
        loadNovel()
        loadSession()
    }
}

@main
struct NovelEngineApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @Environment(\.scenePhase) private var scenePhase
    @State private var isActive = false
    @StateObject private var novelModel = NovelEngineModel()

    var body: some Scene {
        WindowGroup {
            if isActive {
                MainView()
                    .environmentObject(novelModel)
            } else {
                SplashView()
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            withAnimation {
                                isActive = true
                            }
                        }
                    }
            }
        }
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .background || newPhase == .inactive {
                novelModel.saveProgress()
            }
        }
    }
}
