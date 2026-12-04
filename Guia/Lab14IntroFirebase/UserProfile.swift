import Foundation

struct UserProfile: Decodable {
    let email: String
    let displayName: String
    let lastName: String?
    let messageCount: Int
}
