import Vapor
final class USSDController {
    private let service: USSDServiceProtocol

    init(service: USSDServiceProtocol) {
        self.service = service
    }

    func handle(_ req: Request) async throws -> Response {
        let ussdRequest = try req.content.decode(USSDRequest.self)
        let ussdResponse = try await service.handle(request: ussdRequest)
        return Response(status: .ok, body: .init(string: ussdResponse.formatted))
    }
}