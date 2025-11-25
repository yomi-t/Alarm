import AppIntents
import AlarmKit

struct RepeatIntent: LiveActivityIntent {
    @Parameter(title: "alarmID")
    var alarmID: String
    
    static var title: LocalizedStringResource = "Snooze"
    
    func perform() async throws -> some IntentResult {
        guard let id = UUID(uuidString: alarmID) else {
            throw NSError(domain: "com.example.myapp", code: 0, userInfo: nil)
        }
        Task {
            try AlarmManager.shared.stop(id: id)
            try await AlarmManager.shared.scheduleAlarm(preAlertSecond: 10, postAlertSecond: 10)
        }
        return .result()
    }
    
    init(id: UUID) {
        self.alarmID = id.uuidString
    }
    
    init() {
        self.alarmID = ""
    }
}

