import Vapor


func registerUSSDRoutes(on app: Application) {
    let service = USSDService()
    let controller = USSDController(service: service)

    app.group("ussd") { ussd in
        ussd.post(use: controller.handle)
    }
}