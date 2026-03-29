import FirebaseAuth
import Combine

final class AuthManager: ObservableObject {
    @Published private(set) var uid: String?
    private var handle: AuthStateDidChangeListenerHandle?

    static let shared = AuthManager()

    private init() {
        handle = Auth.auth().addStateDidChangeListener { _, user in
            self.uid = user?.uid
            print("🔥 User state changed. UID: \(user?.uid ?? "nil")")
        }

        if Auth.auth().currentUser == nil {
            Auth.auth().signInAnonymously { authResult, error in
                if let error = error {
                    print("❌ Anonymous sign-in failed:", error.localizedDescription)
                    return
                }
                print("✅ Anonymous sign-in succeeded. UID:", authResult?.user.uid ?? "nil")
            }
        } else {
            print("Already signed in. UID:", Auth.auth().currentUser?.uid ?? "nil")
        }
    }

}
