import SwiftUI

private struct MouseStatusRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title).foregroundColor(.secondary)
            Spacer()
            Text(value).multilineTextAlignment(.trailing)
        }
    }
}

struct MouseSettingsView: View {
    @ObservedObject var monitor: InputMonitor

    var body: some View {
        Form {
            Section(header: Text("Sensitivity")) {
                HStack {
                    Text("Pointer multiplier")
                    Spacer()
                    Text(String(format: "%.1fx", monitor.sensitivity))
                        .monospacedDigit()
                        .foregroundColor(.secondary)
                }
                Slider(value: $monitor.sensitivity, in: 0.2...3.0, step: 0.1)
                Button("Reset to default") { monitor.sensitivity = 1.0 }
            }

            Section(header: Text("Live mouse test")) {
                MouseStatusRow(title: "Connection", value: monitor.mouseConnected ? "Connected" : "Not connected")
                MouseStatusRow(title: "Latest movement", value: monitor.mouseMovement)
                MouseStatusRow(title: "Left button", value: monitor.leftPressed ? "Pressed" : "Released")
                MouseStatusRow(title: "Right button", value: monitor.rightPressed ? "Pressed" : "Released")
            }

            Section {
                Text("Sensitivity changes the movement value displayed by KM Controller. iPadOS controls the system pointer and its behavior in other apps.")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle("Mouse")
        .navigationBarTitleDisplayMode(.inline)
    }
}
