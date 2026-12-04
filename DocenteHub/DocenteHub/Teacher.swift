import FirebaseFirestore
import Foundation

struct Teacher: Identifiable, Codable {
    @DocumentID var id: String?
    var fullName = ""
    var email = ""
    var department = ""
    var office = ""
    @ServerTimestamp var createdAt: Timestamp?

    var normalized: Teacher {
        var teacher = self
        teacher.fullName = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        teacher.email = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        teacher.department = department.trimmingCharacters(in: .whitespacesAndNewlines)
        teacher.office = office.trimmingCharacters(in: .whitespacesAndNewlines)
        return teacher
    }

    var isValid: Bool {
        !fullName.isEmpty && fullName.count <= 120 && !department.isEmpty && department.count <= 80
        && !office.isEmpty && office.count <= 80 && email.count <= 254
        && email.range(of: #"^[^\s@]+@[^\s@]+\.[^\s@]+$"#, options: .regularExpression) != nil
    }
}
