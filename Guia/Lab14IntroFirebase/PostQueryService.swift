import FirebaseFirestore
import Foundation

enum PostQuery: String, CaseIterable, Identifiable {
    case swift, aboveTen, newest, firstThree, all, popularity, topFive

    var id: Self { self }

    var title: String {
        switch self {
        case .swift: return "Posts de Swift"
        case .aboveTen: return "Más de 10 likes"
        case .newest: return "Más recientes"
        case .firstThree: return "Primeros tres"
        case .all: return "Todos los posts"
        case .popularity: return "Ordenar por popularidad"
        case .topFive: return "Cinco más populares"
        }
    }

    var description: String {
        switch self {
        case .swift: return "WHERE category == 'swift'"
        case .aboveTen: return "WHERE likes > 10"
        case .newest: return "ORDER BY createdAt DESC"
        case .firstThree: return "ORDER BY documento ASC · LIMIT 3"
        case .all: return "Todos los documentos de posts"
        case .popularity: return "ORDER BY likes DESC"
        case .topFive: return "ORDER BY likes DESC · LIMIT 5"
        }
    }
}

struct PostQueryService {
    private var posts: CollectionReference { Firestore.firestore().collection("posts") }

    func fetch(_ operation: PostQuery) async throws -> [Post] {
        let query: Query
        switch operation {
        case .swift: query = posts.whereField("category", isEqualTo: "swift")
        case .aboveTen: query = posts.whereField("likes", isGreaterThan: 10)
        case .newest: query = posts.order(by: "createdAt", descending: true)
        case .firstThree: query = posts.order(by: FieldPath.documentID()).limit(to: 3)
        case .all: query = posts
        case .popularity: query = posts.order(by: "likes", descending: true)
        case .topFive: query = posts.order(by: "likes", descending: true).limit(to: 5)
        }
        let result = try await query.getDocuments(source: .server)
        return try result.documents.map { try $0.data(as: Post.self) }
    }

    func addSampleData() async throws {
        let samples = [
            ("Introducción a SwiftUI", "swift", 5),
            ("Primeros pasos con Kotlin", "kotlin", 15),
            ("Navegación en iOS", "swift", 10),
            ("Notificaciones en Android", "kotlin", 20),
            ("Colecciones de Firestore", "firebase", 1),
            ("Consultas y límites", "firebase", 32),
            ("Accesibilidad en SwiftUI", "swift", 11),
            ("Pruebas de interfaz", "swift", 8)
        ]
        let batch = Firestore.firestore().batch()
        let start = Date(timeIntervalSince1970: 1_767_225_600)
        for (index, (title, category, likes)) in samples.enumerated() {
            let post = Post(
                title: title,
                content: "Publicación de ejemplo del Laboratorio 15.",
                authorEmail: "demo" + String(index + 1) + "@example.com",
                category: category,
                likes: likes,
                isPublished: true,
                createdAt: start.addingTimeInterval(Double(index) * 86_400)
            )
            let doc = posts.document("lab15-sample-" + String(index + 1))
            batch.setData(try Firestore.Encoder().encode(post), forDocument: doc)
        }
        try await batch.commit()
    }
}
