import Foundation

struct RemoteObject: Identifiable, Decodable {
    let id: String
    let name: String?
    let description: String?
    let isActive: Bool?
    let createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case description
        case isActive = "is_active"
        case createdAt = "created_at"
    }
}
