# Höjom Tank for iPhone

Native SwiftUI + SpriteKit iOS implementation of the top-down tank game.

## Build
The GitHub Actions workflow builds an unsigned iOS Simulator app on a hosted macOS runner. This is a simulator build for validation, not an installable iPhone IPA.

To install on a physical iPhone or distribute with TestFlight, the app must be signed with an Apple Developer team. A Mac is not required for the hosted simulator build, but signing and distribution still require Apple account setup.

## Controls
- Use the lower-left directional pad to move.
- Hold OTISH to fire continuously.
- Player fire interval is 0.12 seconds.
- Five stages, three lives, and score tracking.
