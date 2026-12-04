import SwiftUI

struct QueryTestView: View {
    @State private var selected: PostQuery = .all
    @State private var executed: PostQuery?
    @State private var results: [Post] = []
    @State private var running = false
    @State private var error: String?
    @State private var seeded = false
    private let service = PostQueryService()

    var body: some View {
        List {
            Section("Consulta") {
                Picker("Operación", selection: $selected) {
                    ForEach(PostQuery.allCases) { query in Text(query.title).tag(query) }
                }
                Button("Ejecutar consulta", systemImage: "magnifyingglass") {
                    Task { await run() }
                }
                Button("Add Sample Data", systemImage: "square.and.arrow.down") {
                    Task { await run(seed: true) }
                }
            }
            .disabled(running)
            if running {
                ProgressView("Contactando Firestore…")
            }
            if seeded { Text("Ocho publicaciones de prueba disponibles.").foregroundStyle(.secondary) }
            if let error { Text(error).foregroundStyle(.red) }
            if let executed, !running, error == nil {
                Section {
                    if results.isEmpty {
                        ContentUnavailableView("Sin resultados", systemImage: "tray")
                    }
                    ForEach(results) { post in PostRowView(post: post) }
                } header: {
                    Text(executed.description)
                } footer: {
                    Text(String(results.count) + " resultados")
                }
            }
        }
        .navigationTitle("Consultas")
    }

    @MainActor
    private func run(seed: Bool = false) async {
        guard !running else { return }
        let operation = selected
        running = true
        error = nil
        seeded = false
        defer { running = false }
        do {
            if seed {
                try await service.addSampleData()
                seeded = true
            }
            results = try await service.fetch(operation)
            executed = operation
        } catch {
            self.error = error.localizedDescription
        }
    }
}
