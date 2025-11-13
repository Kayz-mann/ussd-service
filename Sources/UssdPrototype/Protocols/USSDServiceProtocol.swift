import Vapor

protocol USSDServiceProtocol {
    func handle(request: USSDRequest) async throws -> USSDResponse
}