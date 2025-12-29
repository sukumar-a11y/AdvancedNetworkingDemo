import Foundation

protocol NetworkServiceProtocol {
    func fetchObjects() async throws -> [RemoteUser]
}

final class NetworkService: NetworkServiceProtocol {
    private let session: URLSession
    private let decoder: JSONDecoder
    private let url = URL(string: "https://fake-json-api.mock.beeceptor.com/users")!

    init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
        self.decoder.dateDecodingStrategy = .iso8601
    }

    func fetchObjects() async throws -> [RemoteUser] {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw NetworkError.unknown }
        guard (200...299).contains(http.statusCode) else { throw NetworkError.httpStatus(http.statusCode) }
        do {
            return try decoder.decode([RemoteUser].self, from: data)
        } catch {
            do {
                let wrapped = try decoder.decode([String: [RemoteUser]].self, from: data)
                if let arr = wrapped["data"] { return arr }
            } catch { }
            throw NetworkError.decoding(error)
        }
    }
}

enum NetworkError: Error, LocalizedError {
    case transport(Error)
    case httpStatus(Int)
    case decoding(Error)
    case unknown

    var errorDescription: String? {
        switch self {
        case .transport(let e): return "Network error: \(e.localizedDescription)"
        case .httpStatus(let code): return "Server returned HTTP status \(code)"
        case .decoding: return "Failed to decode response"
        case .unknown: return "Unknown network error"
        }
    }
}
