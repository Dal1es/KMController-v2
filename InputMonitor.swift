import Foundation
import GameController
import Combine

/// Reads input devices exposed by iPadOS. It does not inject input into other apps.
final class InputMonitor: ObservableObject {
    @Published private(set) var keyboardConnected = false
    @Published private(set) var mouseConnected = false
    @Published private(set) var controllerConnected = false

    @Published private(set) var controllerName = "No controller"
    @Published private(set) var controllerInput = "No input detected"

    @Published private(set) var lastKey = "None"
    @Published private(set) var lastKeyEventID = UUID()
    @Published private(set) var mouseMovement = "0.0, 0.0"
    @Published private(set) var leftPressed = false
    @Published private(set) var rightPressed = false

    @Published var sensitivity: Double {
        didSet {
            UserDefaults.standard.set(sensitivity, forKey: Self.sensitivityStorageKey)
        }
    }

    private static let sensitivityStorageKey = "KMController.MouseSensitivity"
    private var observers: [NSObjectProtocol] = []

    init() {
        let saved = UserDefaults.standard.double(forKey: Self.sensitivityStorageKey)
        sensitivity = saved == 0 ? 1.0 : min(max(saved, 0.2), 3.0)
        setupNotifications()
        refreshDevices()
    }

    deinit {
        observers.forEach { NotificationCenter.default.removeObserver($0) }
    }

    private func setupNotifications() {
        let center = NotificationCenter.default
        let names: [Notification.Name] = [
            .GCKeyboardDidConnect,
            .GCKeyboardDidDisconnect,
            .GCMouseDidConnect,
            .GCMouseDidDisconnect,
            .GCControllerDidConnect,
            .GCControllerDidDisconnect
        ]

        names.forEach { name in
            let observer = center.addObserver(
                forName: name,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                self?.refreshDevices()
            }
            observers.append(observer)
        }
    }

    func refreshDevices() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.keyboardConnected = GCKeyboard.coalesced != nil
            self.mouseConnected = !GCMouse.mice().isEmpty
            self.controllerConnected = !GCController.controllers().isEmpty
            self.configureKeyboard()
            self.configureMouse()
            self.configureController()
        }
    }

    private func configureKeyboard() {
        guard let keyboard = GCKeyboard.coalesced else {
            keyboardConnected = false
            lastKey = "None"
            return
        }

        keyboard.keyboardInput?.keyChangedHandler = { [weak self] _, _, keyCode, pressed in
            guard pressed else { return }
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.lastKey = "Key code \(keyCode.rawValue)"
                self.lastKeyEventID = UUID()
            }
        }
    }

    private func configureMouse() {
        guard let mouse = GCMouse.mice().first else {
            mouseConnected = false
            leftPressed = false
            rightPressed = false
            return
        }

        mouse.mouseInput?.mouseMovedHandler = { [weak self] _, deltaX, deltaY in
            DispatchQueue.main.async {
                guard let self = self else { return }
                let x = Double(deltaX) * self.sensitivity
                let y = Double(deltaY) * self.sensitivity
                self.mouseMovement = String(format: "%.1f, %.1f", x, y)
            }
        }

        mouse.mouseInput?.leftButton.pressedChangedHandler = { [weak self] _, _, pressed in
            DispatchQueue.main.async { self?.leftPressed = pressed }
        }

        mouse.mouseInput?.rightButton?.pressedChangedHandler = { [weak self] _, _, pressed in
            DispatchQueue.main.async { self?.rightPressed = pressed }
        }
    }

    private func configureController() {
        guard let controller = GCController.controllers().first else {
            controllerConnected = false
            controllerName = "No controller"
            controllerInput = "No input detected"
            return
        }

        controllerConnected = true
        controllerName = controller.vendorName ?? "Connected controller"

        controller.extendedGamepad?.valueChangedHandler = { [weak self] _, _ in
            DispatchQueue.main.async {
                self?.controllerInput = "Input detected"
            }
        }

        controller.microGamepad?.valueChangedHandler = { [weak self] _, _ in
            DispatchQueue.main.async {
                self?.controllerInput = "Input detected"
            }
        }
    }
}
