internal import SwiftUI
import AlarmKit

struct ContentView: View {
    @State private var alarmDate: Date = Date()

    var body: some View {
        Text("アラームを設定する")
            .padding()
        DatePicker("アラーム日時", selection: $alarmDate, displayedComponents: [.date, .hourAndMinute])
        
        Button("設定") {
            Task {
                do {
                    try await AlarmManager.shared.scheduleAlarm(date: alarmDate)
                    print("Alarm set successfully.")
                } catch {
                    print("Error: \(error)")
                }
            }
        }
        .onAppear {
            AlarmManager.shared.checkAuthorization()
        }
    }
}

#Preview {
    ContentView()
}
