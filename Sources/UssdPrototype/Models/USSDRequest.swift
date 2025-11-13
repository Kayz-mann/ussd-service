import Vapor

struct USSDRequest: Content {
    let sessionId: String
    let phoneNumber: String
    let text: String
    let serviceCode: String
}