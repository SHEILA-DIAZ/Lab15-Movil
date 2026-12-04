import FirebaseFirestore

struct TeacherService {
    private var teachers: CollectionReference { Firestore.firestore().collection("teachers") }

    func list() async throws -> [Teacher] {
        let snapshot = try await teachers.getDocuments(source: .server)
        return try snapshot.documents.map { try $0.data(as: Teacher.self) }
    }

    func create(_ teacher: Teacher) async throws {
        let data = try Firestore.Encoder().encode(teacher)
        try await teachers.document().setData(data)
    }
}
