import FirebaseAuth
import FirebaseCore
import GoogleSignIn
import SwiftUI
import UIKit

@main
struct DocenteHubApp: App {
    init() {
        if let path = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist"),
           let options = FirebaseOptions(contentsOfFile: path),
           options.bundleID == Bundle.main.bundleIdentifier {
            FirebaseApp.configure(options: options)
        }
    }

    var body: some Scene {
        WindowGroup {
            GoogleAccessView()
                .tint(.indigo)
                .onOpenURL { _ = GIDSignIn.sharedInstance.handle($0) }
        }
    }
}

struct GoogleAccessView: View {
    @State private var user: User?
    @State private var listener: AuthStateDidChangeListenerHandle?
    @State private var loading = true
    @State private var busy = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            if let user {
                DocenteHomeView(email: user.email ?? "", signOut: signOut)
                    .id(user.uid)
            } else {
                VStack(spacing: 20) {
                    Image(systemName: "person.crop.rectangle.stack.fill")
                        .font(.system(size: 52))
                        .foregroundStyle(.indigo)
                    Text("DocenteHub").font(.largeTitle.bold())
                    Text("Directorio docente y consulta de horarios")
                        .foregroundStyle(.secondary)
                    if loading || busy {
                        ProgressView()
                    } else {
                        Button("Continuar con Google", systemImage: "person.badge.key") {
                            Task { await signIn() }
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(FirebaseApp.app() == nil)
                    }
                    if FirebaseApp.app() == nil {
                        Text("Agrega el archivo de Firebase que corresponde a DocenteHub.")
                            .foregroundStyle(.secondary)
                    }
                }
                .multilineTextAlignment(.center)
                .padding(24)
            }
        }
        .onAppear {
            guard FirebaseApp.app() != nil else { loading = false; return }
            guard listener == nil else { return }
            listener = Auth.auth().addStateDidChangeListener { _, currentUser in
                user = currentUser
                loading = false
            }
        }
        .onDisappear {
            if let listener {
                Auth.auth().removeStateDidChangeListener(listener)
                self.listener = nil
            }
        }
        .alert("Autenticación", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("Aceptar", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
    }

    @MainActor
    private func signIn() async {
        guard !busy else { return }
        let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
            .filter { $0.activationState == .foregroundActive }.flatMap { $0.windows }
        guard let presenter = windows.first(where: { $0.isKeyWindow })?.rootViewController,
              let clientID = FirebaseApp.app()?.options.clientID,
              let schemes = Bundle.main.object(forInfoDictionaryKey: "CFBundleURLTypes") as? [[String: Any]],
              schemes.contains(where: {
                  ($0["CFBundleURLSchemes"] as? [String])?.contains(
                      clientID.split(separator: ".").reversed().joined(separator: ".")
                  ) == true
              }) else {
            errorMessage = "Revisa el esquema REVERSED_CLIENT_ID de Google en la configuración local."
            return
        }
        busy = true
        defer { busy = false }
        do {
            GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)
            let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: presenter)
            guard let token = result.user.idToken?.tokenString else {
                errorMessage = "Google no devolvió un token de identidad."
                return
            }
            let credential = GoogleAuthProvider.credential(
                withIDToken: token, accessToken: result.user.accessToken.tokenString
            )
            _ = try await Auth.auth().signIn(with: credential)
        } catch {
            let failure = error as NSError
            if failure.domain != kGIDSignInErrorDomain || failure.code != GIDSignInError.canceled.rawValue {
                errorMessage = error.localizedDescription
            }
        }
    }

    private func signOut() {
        do {
            try Auth.auth().signOut()
            GIDSignIn.sharedInstance.signOut()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct DocenteHomeView: View {
    let email: String
    let signOut: () -> Void

    var body: some View {
        List {
            Section("Sesión de Google") {
                Label(email, systemImage: "person.crop.circle.fill")
                Button("Cerrar sesión", role: .destructive, action: signOut)
            }
        }
        .navigationTitle("DocenteHub")
    }
}
