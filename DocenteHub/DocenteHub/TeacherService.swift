import FirebaseFirestore

struct TeacherService {
    private var teachers: CollectionReference { Firestore.firestore().collection("teachers") }

    func list(_ filter: TeacherFilter = .all) async throws -> [Teacher] {
        let query: Query
        switch filter {
        case .all:
            query = teachers
        case .department(let department):
            query = teachers.whereField("department", isEqualTo: department)
        case .recent:
            query = teachers.order(by: "createdAt", descending: true).limit(to: 5)
        }
        let snapshot = try await query.getDocuments(source: .server)
        return try snapshot.documents.map { try $0.data(as: Teacher.self) }
    }

    func create(_ teacher: Teacher) async throws {
        let data = try Firestore.Encoder().encode(teacher)
        try await teachers.document().setData(data)
    }
}
