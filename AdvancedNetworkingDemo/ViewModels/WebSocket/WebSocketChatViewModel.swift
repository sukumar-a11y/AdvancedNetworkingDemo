import Foundation
import Combine

@MainActor
final class WebSocketChatViewModel: ObservableObject {
    @Published private(set) var messages: [WSMessage] = []
    @Published private(set) var isConnected: Bool = false
    @Published private(set) var isConnecting: Bool = false
    @Published var errorMessage: String?

    // Editable endpoint shown in the UI
    @Published var endpointString: String

    private let service: WebSocketServiceProtocol

    init(service: WebSocketServiceProtocol, endpoint: URL) {
        self.service = service
        self.endpointString = endpoint.absoluteString
        // Wire callbacks
        self.service.onMessage = { [weak self] result in
            Task { await self?.handleMessage(result) }
        }
        self.service.onConnectionChange = { [weak self] connected in
            Task { await self?.updateConnection(connected: connected) }
        }
    }

    convenience init(service: WebSocketServiceProtocol = WebSocketService(), endpoint: URL? = nil) {
        let url = endpoint ?? URL(string: "wss://echo.websocket.events")!
        self.init(service: service, endpoint: url)
    }

    func connect() {
        guard !isConnected && !isConnecting else { return }
        errorMessage = nil

        // Validate endpoint string
        guard let url = URL(string: endpointString), let scheme = url.scheme?.lowercased(), ["ws", "wss"].contains(scheme) else {
            errorMessage = "Invalid WebSocket URL. Make sure it starts with ws:// or wss://"
            return
        }

        isConnecting = true
        service.connect(url: url)
    }

    func disconnect() {
        service.disconnect()
    }

    func send(_ text: String) {
        let userMsg = WSMessage(text: text, sender: .user)
        messages.append(userMsg)
        Task {
            do {
                try await service.send(text)
            } catch {
                await MainActor.run {
                    if let urlError = error as? URLError, urlError.code == .cannotFindHost {
                        self.errorMessage = "Cannot find the server. Check the WebSocket URL or network."
                    } else {
                        self.errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
                    }
                }
            }
        }
    }

    // MARK: - Private handlers

    private func handleMessage(_ result: Result<String, Error>) async {
        switch result {
        case .failure(let e):
            if let urlError = e as? URLError, urlError.code == .cannotFindHost {
                errorMessage = "Cannot find the server. Check the WebSocket URL or network."
            } else {
                errorMessage = e.localizedDescription
            }
        case .success(let text):
            let remote = WSMessage(text: text, sender: .remote)
            messages.append(remote)
            // lightweight bot behavior
            if text.lowercased().contains("time") {
                try? await Task.sleep(nanoseconds: 300_000_000)
                let bot = WSMessage(text: "Current time: \(Date().formatted())", sender: .bot)
                messages.append(bot)
            } else if text.lowercased().contains("hello") {
                try? await Task.sleep(nanoseconds: 300_000_000)
                let bot = WSMessage(text: "Hi! I'm a demo bot. Ask me for the time.", sender: .bot)
                messages.append(bot)
            }
        }
    }

    private func updateConnection(connected: Bool) async {
        isConnecting = false
        isConnected = connected
    }
}
