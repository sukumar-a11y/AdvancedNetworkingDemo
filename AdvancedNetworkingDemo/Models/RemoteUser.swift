import Foundation

struct RemoteUser: Identifiable, Decodable {
    let id: Int
    let name: String
    let company: String?
    let username: String?
    let email: String?
    let address: String?
    let zip: String?
    let state: String?
    let country: String?
    let phone: String?
    let photo: URL?

    enum CodingKeys: String, CodingKey {
        case id, name, company, username, email, address, zip, state, country, phone, photo
    }
}
