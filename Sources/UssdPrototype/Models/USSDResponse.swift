import Vapor

struct USSDResponse {
    let message: String
    let shouldContinue: Bool

    var formatted: String {
        return (shouldContinue ? "CON " : "END ") + message
    }
}