import Foundation

struct SessionData: Codable {
    var state: String
    var data: [String: String]
}