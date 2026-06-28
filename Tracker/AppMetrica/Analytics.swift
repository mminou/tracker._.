import AppMetricaCore

final class Analytics {
    static func configurate() {
        guard let configuration = AppMetricaConfiguration(apiKey: "3cd09bbb-24be-441b-88eb-923d46727481") else {
            print("AppMetrica: apikey error")
            return
        }
        AppMetrica.activate(with: configuration)
    }
    
    static func doReportEvent(event: String, screen: String, item: String) {
        let params: [AnyHashable: Any] = ["event": event, "screen": screen, "item": item]
        AppMetrica.reportEvent(name: "user_action", parameters: params) { error in
            print(error.localizedDescription)
        }
    }
}
