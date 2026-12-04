import SwiftUI

struct ScheduleView: View {
    @State private var question = ""
    @State private var answer = ""
    @State private var error: String?
    @State private var busy = false
    private let service = AIService()

    var body: some View {
        Form {
            Section("Pregunta sobre un horario") {
                TextField("¿Cuándo atiende el docente?", text: $question, axis: .vertical)
                    .lineLimit(3...6)
                Button("Consultar horario", systemImage: "paperplane") {
                    Task { await submit() }
                }
                .disabled(busy || question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            if busy { ProgressView("Consultando OpenWebUI…") }
            if let error { Text(error).foregroundStyle(.red) }
            if !answer.isEmpty {
                Section("Respuesta de Gemma") {
                    Text(answer).textSelection(.enabled)
                }
            }
        }
        .navigationTitle("Horarios")
    }

    @MainActor
    private func submit() async {
        let prompt = question.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !busy, !prompt.isEmpty else { return }
        busy = true
        answer = ""
        error = nil
        defer { busy = false }
        do {
            answer = try await service.ask(prompt)
        } catch {
            self.error = error.localizedDescription
        }
    }
}
