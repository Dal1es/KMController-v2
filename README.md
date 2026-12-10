# KM Controller

A minimal SwiftUI utility for iPhone and iPad to monitor supported keyboards, mice, and game controllers exposed by iPadOS.

## Features

- Keyboard connection status and key-event monitoring through `GameController`.
- Mouse connection status, movement delta, and left/right button monitoring.
- Adjustable local sensitivity multiplier (saved with `UserDefaults`).
- A draggable, locally saved visual keyboard layout with physical-key assignment capture.
- Basic supported game-controller connection and activity monitoring.
- iPhone and iPad layout support.

## Important iPadOS limitation

KM Controller is a normal sandboxed iOS app. It can observe supported input events delivered to it, but it cannot inject synthetic touches, mouse events, or keyboard events into another app. The key mapper currently stores a visual layout and records physical-key associations; it is not an in-game touch mapper. Mouse sensitivity affects the movement value shown inside KM Controller, not the system pointer speed in other apps.

## Requirements

- Xcode 15 or later recommended.
- iOS/iPadOS deployment target: 15.0.
- Swift 5.

## Open the project

Open `KMController.xcodeproj` in Xcode, select the `KMController` scheme, choose an iPhone or iPad destination, and run. For a physical device, configure your own signing Team in the target's Signing & Capabilities settings.

## GitHub Actions

The workflow in `.github/workflows/build.yml` compiles an unsigned device `.app` and uploads it as an artifact. An unsigned build artifact is not directly installable. To create an installable IPA, it must be signed with a valid development/distribution certificate or processed by a sideloading workflow.
