import Foundation

protocol WebSocketServiceProtocol: AnyObject {
    var isConnected: Bool { get }
    func connect(url: URL)
    func disconnect()
    func send(_ text: String) async throws
    var onMessage: ((Result<String, Error>) -> Void)? { get set }
    var onConnectionChange: ((Bool) -> Void)? { get set }
}

final class WebSocketService: NSObject, WebSocketServiceProtocol {
    private var task: URLSessionWebSocketTask?
    private let session: URLSession
    private(set) var isConnected: Bool = false {
        didSet { onConnectionChange?(isConnected) }
    }
    var onMessage: ((Result<String, Error>) -> Void)?
    var onConnectionChange: ((Bool) -> Void)?

    private var url: URL?
    private var reconnectAttempts = 0
    private var shouldReconnect = true

    init(session: URLSession = .shared) {
        self.session = session
        super.init()
    }

    func connect(url: URL) {
        disconnect()
        self.url = url
        shouldReconnect = true
        reconnectAttempts = 0
        start()
    }

    func disconnect() {
        shouldReconnect = false
        task?.cancel(with: .goingAway, reason: nil)
        task = nil
        isConnected = false
    }

    private func start() {
        guard let url = url else { return }
        let req = URLRequest(url: url)
        task = session.webSocketTask(with: req)
        isConnected = true
        task?.resume()
        listen()
    }

    private func listen() {
        task?.receive { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .failure(let err):
                self.isConnected = false
                self.onMessage?(.failure(err))
                self.task = nil
                if self.shouldReconnect {
                    self.scheduleReconnect()
                }
            case .success(let msg):
                switch msg {
                case .string(let text):
                    self.onMessage?(.success(text))
                case .data(let d):
                    if let text = String(data: d, encoding: .utf8) {
                        self.onMessage?(.success(text))
                    }
                @unknown default:
                    break
                }
                // Continue listening
                self.listen()
            }
        }
    }

    private func scheduleReconnect() {
        reconnectAttempts += 1
        let delay = min(60, pow(2.0, Double(reconnectAttempts)))
        DispatchQueue.global().asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let self = self, self.shouldReconnect else { return }
            self.start()
        }
    }

    func send(_ text: String) async throws {
        guard let task = task else { throw URLError(.notConnectedToInternet) }
        let message = URLSessionWebSocketTask.Message.string(text)
        try await withCheckedThrowingContinuation { (cont: CheckedContinuation<Void, Error>) in
            task.send(message) { error in
                if let e = error { cont.resume(throwing: e) } else { cont.resume(returning: ()) }
            }
        }
    }
}
