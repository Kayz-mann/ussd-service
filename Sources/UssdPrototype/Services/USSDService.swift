import Vapor

final class USSDService: USSDServiceProtocol {
	private var sessions: [String: SessionData] = [:]

    func handle(request: USSDRequest) async throws -> USSDResponse {
        let sessionId = request.sessionId
        let userInput = request.text.trimmingCharacters(in: .whitespacesAndNewlines)
        let phoneNumber = request.phoneNumber

        // New Session
        if userInput.isEmpty {
            sessions[sessionId] = SessionData(state: "main_menu", data: [:])
            return USSDResponse(
                message: """
                Welcome to PayDial
                1. Check Balance
                2. Send Money
                3. Buy Airtime
            """, 
            shouldContinue: true
            )
        }

        // Get session or reset
        guard  var session = sessions[sessionId] else {
            return USSDResponse(message: "Session expired. Please try again", shouldContinue: false)
        }

        switch session.state {
            case "main_menu": 
            switch userInput {
                case "1":
                let balance = try await getBalance(for: phoneNumber)
                // end session after showing balance
                sessions.removeValue(forKey: sessionId)
                return USSDResponse(message: "Your balance is \(balance)", shouldContinue: false)

                case "2":
                session.state = "send_money_number"
                sessions[sessionId] = session
                return USSDResponse(message: "Enter recipient phone number", shouldContinue: true)

                case "3":
                session.state = "buy_airtime_amount"
                sessions[sessionId] = session
                return USSDResponse(message: "Enter airtime amount", shouldContinue: true)

                default: 
                return USSDResponse(message: "Invalid option. Please try again. \n1. Check Balance \n2. Send Money \n3. Buy Airtime", shouldContinue: true)
            }

    case "send_money_number":
        session.data["recipient"] = userInput
        session.state = "send_money_amount"
        sessions[sessionId] = session
        return USSDResponse(message: "Enter amount", shouldContinue: true)

    case "send_money_amount":
        if let amount = Double(userInput) {
            session.data["amount"] = userInput
            session.state = "send_money_confirm"
            sessions[sessionId] = session

            let recipient = session.data["recipient"] ?? "Unknown"
            return USSDResponse(message: "Confirm sending \(userInput) to \(recipient)? \n1. Confirm \n2. Cancel", shouldContinue: true)
        } else {
            return USSDResponse(message: "Invalid amount. Please enter a valid number.", shouldContinue: true)
        }

    case "send_money_confirm":
            if userInput == "1" {
                let success = try await processTransfer(session: session, from: phoneNumber)
                sessions.removeValue(forKey: sessionId)
                return USSDResponse(
                    message: success ? "Transfer successful!" : "Transfer failed.",
                    shouldContinue: false
                )
            } else {
                sessions.removeValue(forKey: sessionId)
                return USSDResponse(message: "Transaction cancelled.", shouldContinue: false)
            }

        case "buy_airtime_amount":
            if let amount = Double(userInput), amount > 0 {
                let success = try await buyAirtime(for: phoneNumber, amount: amount)
                sessions.removeValue(forKey: sessionId)
                return USSDResponse(
                    message: success ? "Airtime purchase successful!" : "Purchase failed.",
                    shouldContinue: false
                )
            } else {
                return USSDResponse(message: "Invalid amount. Try again:", shouldContinue: true)
            }

        default:
            return USSDResponse(message: "Invalid state.", shouldContinue: false)
        }
     }

    }


// MARK: - Helper Methods
extension USSDService {
    private func getBalance(for phoneNumber: String) async throws -> String {
        // fetch from third party
        return "5,000.00"
    }

    private func processTransfer(session: SessionData, from sender: String) async throws -> Bool {
        // Implement logic to move funds
        return true
    }

    private func buyAirtime(for phoneNumber: String, amount: Double) async throws -> Bool {
        // Implement logic to buy airtime
        return true
    }
}