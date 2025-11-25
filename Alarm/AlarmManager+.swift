import AlarmKit
import AppIntents
internal import SwiftUI

extension AlarmManager {
    func requestAlarmAuth() async {
        do {
            let manager = AlarmManager.shared
            let status = try await manager.requestAuthorization()
        } catch {
            print("Failed to request alarm")
        }
    }
    
    func checkAuthorization() -> Void {
        switch AlarmManager.shared.authorizationState {
        case .notDetermined:
            // Manually request authorization
            Task {
                await requestAlarmAuth()
            }
        case .authorized:
            // Proceed with scheduling
            print("alarm authorized")
        case .denied:
            // Inform status is not authorized
            print("alarm denied")
        @unknown default:
            print("alarm auth unknown parameter")
        }
    }
    
    /// Countdown Alarm
    /// @Parameter preAlert:  before alert seconds
    /// @Parameter postAlert: before snooze alert seconds
    func scheduleAlarm(preAlertSecond: Double, postAlertSecond: Double = 5) async throws {
        typealias AlarmConfiguration = AlarmManager.AlarmConfiguration<AlarmData>
        
        let id = UUID()
        let countdownDuration = Alarm.CountdownDuration(preAlert: preAlertSecond, postAlert: postAlertSecond)
        
        let snoozeButton = AlarmButton(
            text: "Snooze",
            textColor: .white,
            systemImageName: "repeat.circle")
        
        let alertPresentation = AlarmPresentation.Alert(
            title: "Good Morning!",
            secondaryButton: snoozeButton,
            secondaryButtonBehavior: .countdown
        )
        
        let attributes = AlarmAttributes<AlarmData>(
            presentation: AlarmPresentation(
                alert: alertPresentation),
            tintColor: Color.green)
        
        let alarmConfiguration = AlarmConfiguration(
            countdownDuration: countdownDuration,
            attributes: attributes)
        
        try await AlarmManager.shared.schedule(id: id, configuration: alarmConfiguration)
    }
    
    /// Schedule alarm with Date
    func scheduleAlarm(date: Date) async throws {
        typealias AlarmConfiguration = AlarmManager.AlarmConfiguration<AlarmData>

        let id = UUID()
        let scheduleFixed = Alarm.Schedule.fixed(date)
        
        let snoozeButton = AlarmButton(
            text: "Snooze",
            textColor: .white,
            systemImageName: "repeat.circle")
        
        let alertPresentation = AlarmPresentation.Alert(
            title: "Good Morning!",
            secondaryButton: snoozeButton,
            secondaryButtonBehavior: .countdown
        )
        
        let attributes = AlarmAttributes<AlarmData>(
            presentation: AlarmPresentation(
                alert: alertPresentation),
            tintColor: Color.green)
        
        let alarmConfiguration = AlarmConfiguration(
            schedule: scheduleFixed,
            attributes: attributes,
            secondaryIntent: RepeatIntent(id: id)
        )
        
        try await AlarmManager.shared.schedule(id: id, configuration: alarmConfiguration)
    }
    
    /// Schedule alarm with Weekly Recurrence
    /// @Parameter week:  array of weekdays
    /// @Parameter hour: hour of day
    /// @Parameter minute: minute of hour
    func scheduleAlarm(week: [Locale.Weekday], hour: Int, minute: Int) {
        typealias AlarmConfiguration = AlarmManager.AlarmConfiguration<AlarmData>

        let id = UUID()
        
        let time = Alarm.Schedule.Relative.Time(hour: hour, minute: minute)
        let recurrence = Alarm.Schedule.Relative.Recurrence.weekly(week)
        
        let schedule = Alarm.Schedule.Relative(time: time, repeats: recurrence)
    }
}

