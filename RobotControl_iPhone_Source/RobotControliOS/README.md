# ROBOT CONTROL — iPhone source project

This is **source code, not a compiled or signed IPA**. It is a SwiftUI iOS 16+ starter app.

## Implemented
- Dark crimson iPhone UI
- Local device name, model, iOS version, and battery reading
- Explicit local consent toggle and revoke button
- Dashboard URL configuration and network reachability test
- No background monitoring or screen capture

## Not implemented
- Authentication/pairing to the dashboard
- Remote iPhone telemetry uploads
- ReplayKit broadcast extension, Windows screen receiver, or screen streaming
- Remote shutdown or remote touchscreen control (not available to ordinary iOS apps)

## Build
1. Obtain access to macOS/Xcode (a cloud macOS build service works from Windows).
2. Install Xcode and XcodeGen (`brew install xcodegen`).
3. Run `xcodegen generate` in this folder, then open `RobotControl.xcodeproj`.
4. Set your Apple signing team and a unique bundle identifier.
5. Build/archive in Xcode, then export a signed IPA using an available distribution method.

## Networking
The existing Windows dashboard listens on `127.0.0.1:5000`, which is **not reachable from an iPhone**. This starter only checks reachability, not authentication. Do not expose the Flask development server to the public internet. For later remote connectivity, deploy a proper HTTPS server with authentication, per-device consent, and session revocation.

## Verification
Files and project definition were generated on Linux. No Xcode compilation or iPhone runtime test was possible in this environment.
