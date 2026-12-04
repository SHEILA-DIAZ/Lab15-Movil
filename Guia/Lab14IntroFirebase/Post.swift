import FirebaseFirestore
import Foundation

struct Post: Identifiable, Codable {
    @DocumentID var id: String?
    let title: String
    let content: String
    let authorEmail: String
    let category: String
    let likes: Int
    let isPublished: Bool
    let createdAt: Date
}
