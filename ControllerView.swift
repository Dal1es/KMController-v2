import SwiftUI

private struct StatusRow: View {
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

struct ControllerView: View {
    @ObservedObject var monitor: InputMonitor

    var body: some View {
        Form {
            Section(header: Text("Controller status")) {
                StatusRow(title: "Connection", value: monitor.controllerConnected ? "Connected" : "Not connected")
                StatusRow(title: "Device", value: monitor.controllerName)
            }

            Section(header: Text("Input test")) {
                Text(monitor.controllerInput)
                    .font(.body.weight(.medium))
                Text("Press a button or move a stick on a connected supported controller to check whether iPadOS reports activity.")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }

            Section {
                Button {
                    monitor.refreshDevices()
                } label: {
                    Label("Refresh controller", systemImage: "arrow.clockwise")
                }
            }

            Section {
                Text("This screen monitors controllers exposed through Apple's GameController framework. It does not create a virtual controller or inject controller input into another app.")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle("Controller")
        .navigationBarTitleDisplayMode(.inline)
    }
}
