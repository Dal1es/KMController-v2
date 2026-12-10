import SwiftUI
import UIKit

struct ContentView: View {
    @StateObject private var monitor = InputMonitor()

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("KM Controller")
                            .font(.largeTitle.weight(.bold))
                        Text("Your input devices, in one place.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }

                    VStack(spacing: 10) {
                        DeviceStatusCard(title: "Keyboard", subtitle: monitor.keyboardConnected ? "Connected" : "Not connected", symbol: "keyboard", connected: monitor.keyboardConnected)
                        DeviceStatusCard(title: "Mouse", subtitle: monitor.mouseConnected ? "Connected" : "Not connected", symbol: "computermouse", connected: monitor.mouseConnected)
                        DeviceStatusCard(title: "Controller", subtitle: monitor.controllerConnected ? monitor.controllerName : "Not connected", symbol: "gamecontroller", connected: monitor.controllerConnected)
                    }

                    GroupBox {
                        VStack(spacing: 12) {
                            DashboardValueRow(title: "Last key", value: monitor.lastKey)
                            Divider()
                            DashboardValueRow(title: "Mouse delta", value: monitor.mouseMovement)
                            Divider()
                            DashboardValueRow(title: "Left click", value: monitor.leftPressed ? "Pressed" : "Released")
                            Divider()
                            DashboardValueRow(title: "Right click", value: monitor.rightPressed ? "Pressed" : "Released")
                        }
                        .padding(.vertical, 4)
                    } label: {
                        Label("Live input", systemImage: "waveform")
                    }

                    VStack(spacing: 10) {
                        NavigationLink(destination: KeyMapperView(monitor: monitor)) {
                            FeatureRow(title: "Keyboard", subtitle: "Test keys and manage your layout", symbol: "keyboard")
                        }
                        NavigationLink(destination: MouseSettingsView(monitor: monitor)) {
                            FeatureRow(title: "Mouse", subtitle: "Sensitivity and button testing", symbol: "computermouse")
                        }
                        NavigationLink(destination: ControllerView(monitor: monitor)) {
                            FeatureRow(title: "Controller", subtitle: "Connection and input testing", symbol: "gamecontroller")
                        }
                    }

                    Button {
                        monitor.refreshDevices()
                    } label: {
                        Label("Refresh devices", systemImage: "arrow.clockwise")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(.primary)

                    Text("KM Controller can monitor supported input devices. iPadOS does not let a regular app inject keyboard, mouse, or touch input into another app.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(20)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

private struct DeviceStatusCard: View {
    let title: String
    let subtitle: String
    let symbol: String
    let connected: Bool

    var body: some View {
        HStack(spacing: 13) {
            Image(systemName: symbol)
                .font(.title3)
                .frame(width: 44, height: 44)
                .background(Color(uiColor: .tertiarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.headline)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            Spacer()
            Image(systemName: connected ? "checkmark.circle.fill" : "minus.circle")
                .foregroundColor(connected ? .green : .secondary)
        }
        .padding(14)
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

private struct DashboardValueRow: View {
    let title: String
    let value: String
    var body: some View {
        HStack {
            Text(title).foregroundColor(.secondary)
            Spacer(minLength: 12)
            Text(value).fontWeight(.medium).lineLimit(1)
        }
    }
}

struct FeatureRow: View {
    let title: String
    let subtitle: String
    let symbol: String

    var body: some View {
        HStack(spacing: 13) {
            Image(systemName: symbol)
                .font(.title3)
                .frame(width: 44, height: 44)
                .background(Color(uiColor: .tertiarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.headline).foregroundColor(.primary)
                Text(subtitle).font(.caption).foregroundColor(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundColor(Color(uiColor: .tertiaryLabel))
        }
        .padding(14)
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
