import SwiftUI

struct TeacherDirectoryView: View {
    let email: String
    let signOut: () -> Void

    @State private var teachers: [Teacher] = []
    @State private var draft = Teacher()
    @State private var searchDepartment = ""
    @State private var filter = TeacherFilter.all
    @State private var loading = false
    @State private var saving = false
    @State private var error: String?
    private let service = TeacherService()

    private func apply(_ nextFilter: TeacherFilter) {
        filter = nextFilter
        teachers = []
        Task { await load() }
    }

    var body: some View {
        List {
            Section("Sesión de Google") {
                Label(email, systemImage: "person.crop.circle.fill")
                Button("Cerrar sesión", role: .destructive, action: signOut)
            }
            Section("Horarios") {
                NavigationLink {
                    ScheduleView()
                } label: {
                    Label("Consultar a Gemma", systemImage: "calendar.badge.clock")
                }
            }
            Section("Registrar docente") {
                TextField("Nombre completo", text: $draft.fullName)
                TextField("Correo", text: $draft.email)
                    .keyboardType(.emailAddress).textInputAutocapitalization(.never).autocorrectionDisabled()
                TextField("Departamento", text: $draft.department)
                TextField("Oficina", text: $draft.office)
                if saving { ProgressView("Guardando docente…") }
                Button("Guardar docente", systemImage: "person.badge.plus") {
                    Task { await save() }
                }
                .disabled(saving || loading || !draft.normalized.isValid)
            }
            Section("Consultas de Firestore") {
                TextField("Departamento exacto", text: $searchDepartment)
                Button("Por departamento", systemImage: "line.3.horizontal.decrease") {
                    apply(.department(searchDepartment.trimmingCharacters(in: .whitespacesAndNewlines)))
                }
                .disabled(searchDepartment.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                Button("Cinco docentes recientes", systemImage: "clock") { apply(.recent) }
                Button("Todos los docentes", systemImage: "person.2") { apply(.all) }
            }
            .disabled(loading || saving)
            Section(filter.title) {
                if loading {
                    ProgressView("Consultando Firestore…")
                } else if teachers.isEmpty && error == nil {
                    ContentUnavailableView("Sin docentes", systemImage: "person.2")
                }
                if let error {
                    Text(error).foregroundStyle(.red)
                    Button("Reintentar") { Task { await load() } }
                }
                ForEach(teachers) { teacher in
                    NavigationLink {
                        Form {
                            LabeledContent("Correo", value: teacher.email)
                            LabeledContent("Departamento", value: teacher.department)
                            LabeledContent("Oficina", value: teacher.office)
                        }
                        .navigationTitle(teacher.fullName)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(teacher.fullName).font(.headline)
                            Text(teacher.department).font(.subheadline).foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle("DocenteHub")
        .task { await load() }
        .refreshable { await load() }
    }

    @MainActor
    private func load() async {
        guard !loading else { return }
        loading = true
        error = nil
        defer { loading = false }
        do {
            teachers = try await service.list(filter)
        } catch {
            self.error = error.localizedDescription
        }
    }

    @MainActor
    private func save() async {
        let teacher = draft.normalized
        guard !saving, teacher.isValid else { return }
        saving = true
        defer { saving = false }
        do {
            try await service.create(teacher)
            draft = Teacher()
            filter = .all
            await load()
        } catch {
            self.error = error.localizedDescription
        }
    }
}
