enum TeacherFilter {
    case all
    case department(String)
    case recent

    var title: String {
        switch self {
        case .all: return "Directorio"
        case .department(let value): return "Departamento · " + value
        case .recent: return "Docentes más recientes"
        }
    }
}
