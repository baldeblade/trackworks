# NOVA

NOVA is a dark-luxury, futuristic SwiftUI iOS AI client concept.

## Current prototype
- Native SwiftUI interface for iOS 17+
- Dark visual theme with a purple-lit mascot illustration
- Local chat UI and basic message history sheet

## Not connected yet
- Real AI responses require a secure backend and model provider.
- No API secrets should be embedded in the iOS app.
- This source does not yet produce a signed, installable IPA.
- The mascot is currently drawn in SwiftUI, not a rigged 3D character.

## Build
Generate an Xcode project with XcodeGen:
`xcodegen generate --spec project.yml`

Then open `NOVA.xcodeproj` in Xcode and build for an iOS simulator or a properly provisioned device.
