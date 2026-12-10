import SwiftUI

struct KeyItem: Identifiable, Codable {
    var id: UUID
    var title: String
    var x: Double
    var y: Double

    init(title: String, x: Double, y: Double) {
        id = UUID()
        self.title = title
        self.x = x
        self.y = y
    }
}

final class KeyMapperModel: ObservableObject {
    @Published var keys: [KeyItem] = [] { didSet { save() } }
    @Published var assignments: [String: String] = [:] { didSet { save() } }

    private let storageKey = "KMController.KeyMapper"

    init() { load() }

    func addKey(_ title: String) {
        let index = keys.count
        let x = 0.25 + Double(index % 3) * 0.25
        let y = 0.30 + Double(index / 3) * 0.18
        keys.append(KeyItem(title: title, x: min(x, 0.9), y: min(y, 0.9)))
    }

    func removeKey(_ id: UUID) {
        keys.removeAll { $0.id == id }
        assignments.removeValue(forKey: id.uuidString)
    }

    func moveKey(_ id: UUID, x: Double, y: Double) {
        guard let index = keys.firstIndex(where: { $0.id == id }) else { return }
        keys[index].x = min(max(x, 0.06), 0.94)
        keys[index].y = min(max(y, 0.08), 0.92)
        save()
    }

    func assign(_ id: UUID, to key: String) {
        assignments[id.uuidString] = key
    }

    private func save() {
        let payload = StoredKeyMapperData(keys: keys, assignments: assignments)
        guard let data = try? JSONEncoder().encode(payload) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let payload = try? JSONDecoder().decode(StoredKeyMapperData.self, from: data) else { return }
        keys = payload.keys
        assignments = payload.assignments
    }
}

private struct StoredKeyMapperData: Codable {
    let keys: [KeyItem]
    let assignments: [String: String]
}

struct KeyMapperView: View {
    @ObservedObject var monitor: InputMonitor
    @StateObject private var model = KeyMapperModel()
    @State private var selectedID: UUID?
    @State private var listening = false
    @State private var capturedKey = "No key captured yet"

    private let availableKeys = ["W", "A", "S", "D", "Space", "Shift", "Ctrl", "E", "R", "F", "Q", "1", "2", "3", "4"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Arrange your layout")
                    .font(.title2.weight(.bold))
                Text("Add labels and move them around. This saves a visual layout; it does not send touches to other apps.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                ZStack {
                    RoundedRectangle(cornerRadius: 18)
                        .fill(Color(uiColor: .secondarySystemGroupedBackground))
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Color(uiColor: .separator).opacity(0.35), style: StrokeStyle(lineWidth: 1, dash: [5]))
                    GeometryReader { geometry in
                        ForEach(model.keys) { key in
                            Text(key.title)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(selectedID == key.id ? .white : .primary)
                                .frame(width: 48, height: 48)
                                .background(selectedID == key.id ? Color.primary : Color(uiColor: .tertiarySystemGroupedBackground))
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Color(uiColor: .separator).opacity(0.4), lineWidth: 1))
                                .position(x: key.x * geometry.size.width, y: key.y * geometry.size.height)
                                .onTapGesture { selectedID = key.id }
                                .gesture(DragGesture().onEnded { value in
                                    let x = key.x + value.translation.width / max(geometry.size.width, 1)
                                    let y = key.y + value.translation.height / max(geometry.size.height, 1)
                                    model.moveKey(key.id, x: x, y: y)
                                })
                        }
                    }
                }
                .frame(height: 270)

                if let selected = model.keys.first(where: { $0.id == selectedID }) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Selected: \(selected.title)").font(.headline)
                        Text("Physical key: \(model.assignments[selected.id.uuidString] ?? "Not assigned")")
                            .font(.subheadline).foregroundColor(.secondary)
                        Button {
                            listening = true
                            capturedKey = "Press a key on your connected keyboard…"
                        } label: {
                            Label(listening ? "Listening…" : "Assign physical key", systemImage: "keyboard")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        Text(capturedKey).font(.caption).foregroundColor(.secondary)
                        Button("Remove selected key", role: .destructive) {
                            model.removeKey(selected.id)
                            selectedID = nil
                            listening = false
                        }
                    }
                    .padding(14)
                    .background(Color(uiColor: .secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                Text("Add a layout key").font(.headline)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 64))], spacing: 8) {
                    ForEach(availableKeys, id: \.self) { key in
                        Button(key) { model.addKey(key) }
                            .buttonStyle(.bordered)
                            .tint(.primary)
                    }
                }
            }
            .padding(20)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("Keyboard")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: monitor.lastKeyEventID) { _ in
            guard listening, let id = selectedID else { return }
            capturedKey = "Captured: \(monitor.lastKey)"
            model.assign(id, to: monitor.lastKey)
            listening = false
        }
    }
}
