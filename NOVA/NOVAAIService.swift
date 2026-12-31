import Foundation

enum NOVAServiceError: LocalizedError {
    case missingEndpoint
    case invalidResponse
    case server(String)

    var errorDescription: String? {
        switch self {
        case .missingEndpoint:
            return "AI-сервер ещё не настроен. Адрес сервера будет добавлен после его развёртывания."
        case .invalidResponse:
            return "Сервер вернул ответ в неподдерживаемом формате."
        case .server(let message):
            return message
        }
    }
}

struct NOVAChatMessage: Encodable {
    let role: String
    let content: String
}

struct NOVAChatRequest: Encodable {
    let messages: [NOVAChatMessage]
}

struct NOVAChatResponse: Decodable {
    let reply: String
}

/// Client for the private NOVA backend.
/// The provider's secret key must live on the server, never in this app.
enum NOVAAIService {
    static func send(_ messages: [NOVAChatMessage]) async throws -> String {
        guard
            let rawURL = Bundle.main.object(forInfoDictionaryKey: "NOVA_API_BASE_URL") as? String,
            !rawURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
            let baseURL = URL(string: rawURL),
            let scheme = baseURL.scheme?.lowercased(),
            (scheme == "https" || scheme == "http"),
            baseURL.host != nil
        else { throw NOVAServiceError.missingEndpoint }

        let url = baseURL.appendingPathComponent("v1").appendingPathComponent("chat")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 75
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(NOVAChatRequest(messages: messages))

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw NOVAServiceError.invalidResponse }
        guard (200...299).contains(http.statusCode) else {
            let serverMessage = (try? JSONDecoder().decode(NOVAChatResponse.self, from: data).reply)
            throw NOVAServiceError.server(serverMessage ?? "Ошибка AI-сервера (\(http.statusCode)).")
        }
        guard let decoded = try? JSONDecoder().decode(NOVAChatResponse.self, from: data),
              !decoded.reply.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        else { throw NOVAServiceError.invalidResponse }
        return decoded.reply
    }
}