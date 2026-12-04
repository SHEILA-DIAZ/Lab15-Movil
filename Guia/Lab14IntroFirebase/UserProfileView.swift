import SwiftUI

struct UserProfileView: View {
    let userID: String
    @State private var profile: UserProfile?
    @State private var displayName = ""
    @State private var lastName = ""
    @State private var running = false
    @State private var loaded = false
    @State private var error: String?
    private let service = UserProfileService()

    private var first: String { displayName.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var last: String { lastName.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        Form {
            if let profile {
                Section {
                    VStack(spacing: 9) {
                        Text(profile.displayName.prefix(1).uppercased())
                            .font(.title.bold())
                            .foregroundStyle(.white)
                            .frame(width: 62, height: 62)
                            .background(.indigo, in: Circle())
                            .accessibilityHidden(true)
                        Text([profile.displayName, profile.lastName ?? ""].filter { !$0.isEmpty }.joined(separator: " "))
                            .font(.headline)
                        Text(profile.email).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    LabeledContent("Mensajes enviados", value: String(profile.messageCount))
                }
            }
            if loaded {
                Section(profile == nil ? "Crear perfil" : "Editar perfil") {
                    TextField("Nombre", text: $displayName).textContentType(.givenName)
                    TextField("Apellido", text: $lastName).textContentType(.familyName)
                    Button("Guardar") { Task { await update(save: true) } }
                        .disabled(running || first.isEmpty || last.isEmpty || first.count > 80 || last.count > 80)
                }
            }
            if running { ProgressView() }
            if let error {
                Text(error).foregroundStyle(.red)
                Button("Volver a cargar") { Task { await update(save: false) } }.disabled(running)
            }
        }
        .navigationTitle("Mi perfil")
        .task { await update(save: false) }
        .refreshable { await update(save: false) }
    }

    @MainActor
    private func update(save: Bool) async {
        guard !running else { return }
        running = true
        error = nil
        defer { running = false }
        do {
            if save { try await service.save(uid: userID, displayName: first, lastName: last) }
            profile = try await service.load(uid: userID)
            displayName = profile?.displayName ?? ""
            lastName = profile?.lastName ?? ""
            loaded = true
        } catch {
            self.error = error.localizedDescription
        }
    }
}
