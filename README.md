# USSD Prototype

A mobile money USSD application built with the Vapor web framework for Swift. This prototype demonstrates a multi-step interactive USSD menu system similar to mobile banking services.

## Features

- **Check Balance**: View account balance instantly
- **Send Money**: Multi-step money transfer with recipient entry, amount input, and confirmation
- **Buy Airtime**: Quick airtime purchase flow
- **Session Management**: Maintains user state across multiple interactions
- **Stateful Navigation**: Handles complex multi-step transactions

## Project Structure

```
Sources/UssdPrototype/
├── Controllers/
│   └── USSDController.swift      # Handles incoming USSD requests
├── Services/
│   └── USSDService.swift          # Core business logic and session management
├── Models/
│   ├── USSDRequest.swift          # Request data model
│   ├── USSDResponse.swift         # Response data model
│   └── SessionData.swift          # Session state management
├── Protocols/
│   └── USSDServiceProtocol.swift  # Service protocol definition
├── Routes/
│   └── USSDRoutes.swift           # Route registration
└── routes.swift                   # Main route configuration
```

## Getting Started

### Build the project
```bash
swift build
```

### Run the server
```bash
swift run
```

The server will start on `http://127.0.0.1:8080`

### Run tests
```bash
swift test
```

## API Usage

The USSD endpoint accepts POST requests at `/ussd` with the following JSON structure:

```json
{
  "sessionId": "unique-session-id",
  "serviceCode": "*123#",
  "phoneNumber": "1234567890",
  "text": "user-input"
}
```

### Testing the API

#### Start a new session (main menu)
```bash
curl -X POST http://127.0.0.1:8080/ussd \
  -H "Content-Type: application/json" \
  -d '{"sessionId": "test123", "serviceCode": "*123#", "phoneNumber": "1234567890", "text": ""}'
```

Response:
```
CON Welcome to PayDial
    1. Check Balance
    2. Send Money
    3. Buy Airtime
```

#### Check Balance (Option 1)
```bash
curl -X POST http://127.0.0.1:8080/ussd \
  -H "Content-Type: application/json" \
  -d '{"sessionId": "test123", "serviceCode": "*123#", "phoneNumber": "1234567890", "text": "1"}'
```

Response:
```
END Your balance is 5,000.00
```

#### Send Money Flow (Option 2)

1. Select "Send Money":
```bash
curl -X POST http://127.0.0.1:8080/ussd \
  -H "Content-Type: application/json" \
  -d '{"sessionId": "test456", "serviceCode": "*123#", "phoneNumber": "1234567890", "text": "2"}'
```

2. Enter recipient phone number:
```bash
curl -X POST http://127.0.0.1:8080/ussd \
  -H "Content-Type: application/json" \
  -d '{"sessionId": "test456", "serviceCode": "*123#", "phoneNumber": "1234567890", "text": "0987654321"}'
```

3. Enter amount:
```bash
curl -X POST http://127.0.0.1:8080/ussd \
  -H "Content-Type: application/json" \
  -d '{"sessionId": "test456", "serviceCode": "*123#", "phoneNumber": "1234567890", "text": "1000"}'
```

4. Confirm transfer:
```bash
curl -X POST http://127.0.0.1:8080/ussd \
  -H "Content-Type: application/json" \
  -d '{"sessionId": "test456", "serviceCode": "*123#", "phoneNumber": "1234567890", "text": "1"}'
```

Response:
```
END Transfer successful!
```

#### Buy Airtime (Option 3)
```bash
curl -X POST http://127.0.0.1:8080/ussd \
  -H "Content-Type: application/json" \
  -d '{"sessionId": "test789", "serviceCode": "*123#", "phoneNumber": "1234567890", "text": "3"}' && \
curl -X POST http://127.0.0.1:8080/ussd \
  -H "Content-Type: application/json" \
  -d '{"sessionId": "test789", "serviceCode": "*123#", "phoneNumber": "1234567890", "text": "500"}'
```

Response:
```
END Airtime purchase successful!
```

## USSD Response Prefixes

- `CON` - Continue: Indicates the session continues and expects more user input
- `END` - End: Indicates the session terminates and displays final message

## Session Management

The application maintains in-memory session state using the `sessionId` field. Each session tracks:
- Current navigation state (main menu, send money flow, etc.)
- Transaction data (recipient, amount, etc.)
- User context

**Note**: Sessions expire if the `sessionId` is not maintained across requests.

## Troubleshooting

### Port already in use
If you see "Address already in use (errno: 48)", find and kill the existing process:
```bash
lsof -i :8080
kill <PID>
```

### See more

- [Vapor Website](https://vapor.codes)
- [Vapor Documentation](https://docs.vapor.codes)
- [Vapor GitHub](https://github.com/vapor)
- [Vapor Community](https://github.com/vapor-community)
