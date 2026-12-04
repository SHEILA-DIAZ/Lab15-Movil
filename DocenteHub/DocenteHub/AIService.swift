import Foundation

struct AIService {
    private struct Configuration: Decodable {
        let baseURL: String
        let apiKey: String
        let model: String
    }

    private struct Message: Codable {
        let role: String
        let content: String
    }

    private struct Request: Encodable {
        let model: String
        let messages: [Message]
        let stream = false
    }

    private struct Response: Decodable {
        struct Choice: Decodable {
            let message: Message
        }

        let choices: [Choice]
    }

    enum Failure: LocalizedError {
        case configuration, credentials, network, response, server(Int)

        var errorDescription: String? {
            switch self {
            case .configuration: return "Falta configurar la dirección, la clave o el modelo de OpenWebUI."
            case .credentials: return "OpenWebUI rechazó la autenticación o el acceso al modelo."
            case .network: return "No se pudo conectar con OpenWebUI. Revisa la red y la dirección del servidor."
            case .response: return "OpenWebUI devolvió una respuesta sin contenido válido."
            case .server(let status): return "OpenWebUI devolvió un error HTTP (" + String(status) + ")."
            }
        }
    }

    func ask(_ question: String) async throws -> String {
        guard let file = Bundle.main.url(forResource: "OpenWebUI", withExtension: "plist"),
              let data = try? Data(contentsOf: file),
              let config = try? PropertyListDecoder().decode(Configuration.self, from: data),
              let baseURL = URL(string: config.baseURL.trimmingCharacters(in: .whitespacesAndNewlines)),
              let host = baseURL.host?.lowercased(),
              !host.isEmpty, host != "localhost", !host.hasSuffix(".localhost"),
              !host.hasPrefix("127."), host != "::1", host != "[::1]",
              baseURL.scheme == "https" || baseURL.scheme == "http",
              baseURL.user == nil, baseURL.password == nil,
              baseURL.query == nil, baseURL.fragment == nil,
              !config.apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !config.model.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw Failure.configuration
        }

        let endpoint = baseURL.appendingPathComponent("api")
            .appendingPathComponent("chat").appendingPathComponent("completions")
        var request = URLRequest(url: endpoint, timeoutInterval: 60)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer " + config.apiKey, forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONEncoder().encode(Request(model: config.model, messages: [
            Message(role: "system", content: "Responde en español sobre horarios docentes según la información configurada en OpenWebUI. Si no dispones de datos confirmados, indícalo. No inventes horarios."),
            Message(role: "user", content: question)
        ]))

        let result: (Data, URLResponse)
        do {
            result = try await URLSession.shared.data(for: request)
        } catch is URLError {
            try Task.checkCancellation()
            throw Failure.network
        }
        guard let http = result.1 as? HTTPURLResponse else { throw Failure.response }
        switch http.statusCode {
        case 200..<300: break
        case 401, 403: throw Failure.credentials
        default: throw Failure.server(http.statusCode)
        }

        guard let decoded = try? JSONDecoder().decode(Response.self, from: result.0),
              let answer = decoded.choices.first?.message.content.trimmingCharacters(in: .whitespacesAndNewlines),
              !answer.isEmpty else {
            throw Failure.response
        }
        return answer
    }
}
