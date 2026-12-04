import SwiftUI

struct NotificationView: View {
    @State private var title = ""
    @State private var subtitle = ""
    @State private var message = ""
    @State private var status: String?
    @State private var running = false
    private let service = NotificationService()

    var body: some View {
        Form {
            Section("Permisos") {
                Button("Solicitar permiso", systemImage: "bell.badge") {
                    Task { await perform(send: false) }
                }
                .disabled(running)
            }
            Section("Notificación local") {
                TextField("Título", text: $title)
                TextField("Subtítulo", text: $subtitle)
                TextField("Cuerpo", text: $message, axis: .vertical)
                Button("Enviar notificación local", systemImage: "paperplane") {
                    Task { await perform(send: true) }
                }
                .disabled(running || [title, subtitle, message].contains { trimmed($0).isEmpty })
            }
            if running { ProgressView() }
            if let status { Text(status) }
        }
        .navigationTitle("Notificaciones")
    }

    private func trimmed(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    @MainActor
    private func perform(send: Bool) async {
        guard !running else { return }
        running = true
        defer { running = false }
        do {
            if send {
                let scheduled = try await service.sendLocal(
                    title: trimmed(title), subtitle: trimmed(subtitle), body: trimmed(message)
                )
                status = scheduled ? "Notificación local programada." : "Autoriza las notificaciones en Ajustes."
            } else {
                let allowed = try await service.requestPermission()
                status = allowed ? "Permiso concedido." : "Autoriza las notificaciones en Ajustes."
            }
        } catch {
            status = error.localizedDescription
        }
    }
}
