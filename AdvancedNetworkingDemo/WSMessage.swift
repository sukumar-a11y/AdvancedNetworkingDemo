import Foundation

struct WSMessage: Identifiable, Equatable {
    let id: UUID
    let text: String
    let sender: Sender
    let timestamp: Date

    enum Sender {
        case user, remote, bot
    }

    init(id: UUID = .init(), text: String, sender: Sender, timestamp: Date = Date()) {
        self.id = id
        self.text = text
        self.sender = sender
        self.timestamp = timestamp
    }
}
