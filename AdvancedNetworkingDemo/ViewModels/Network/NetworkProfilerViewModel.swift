import Foundation
import Combine

@MainActor
final class NetworkProfilerViewModel: ObservableObject {
    @Published private(set) var objects: [RemoteUser] = []
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var lastFetched: Date?

    private let service: NetworkServiceProtocol
    private var task: Task<Void, Never>?

    init(service: NetworkServiceProtocol = NetworkService()) {
        self.service = service
    }

    func refresh() {
        task?.cancel()
        isLoading = true
        errorMessage = nil
        task = Task { [weak self] in
            guard let self = self else { return }
            do {
                let objs = try await self.service.fetchObjects()
                self.objects = objs
                self.lastFetched = Date()
                self.isLoading = false
            } catch is CancellationError {
                // ignore
                self.isLoading = false
            } catch {
                self.errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
                self.isLoading = false
            }
        }
    }
}
