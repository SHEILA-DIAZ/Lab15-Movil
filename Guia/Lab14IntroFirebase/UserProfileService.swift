import FirebaseAuth
import FirebaseFirestore
import Foundation

struct UserProfileService {
    static func document(uid: String) -> DocumentReference {
        Firestore.firestore().collection("users").document(uid)
    }

    func load(uid: String) async throws -> UserProfile? {
        let result = try await Self.document(uid: uid).getDocument(source: .server)
        return result.exists ? try result.data(as: UserProfile.self) : nil
    }

    func save(uid: String, displayName: String, lastName: String) async throws {
        guard let user = Auth.auth().currentUser, user.uid == uid, let email = user.email else {
            throw CocoaError(.userCancelled)
        }
        let ref = Self.document(uid: uid)
        _ = try await Firestore.firestore().runTransaction { transaction, errorPointer in
            do {
                let previous = try transaction.getDocument(ref)
                var changes: [String: Any] = ["email": email, "displayName": displayName, "lastName": lastName]
                if !previous.exists { changes["messageCount"] = 0 }
                transaction.setData(changes, forDocument: ref, merge: true)
            } catch {
                errorPointer?.pointee = error as NSError
            }
            return nil
        }
    }
}
