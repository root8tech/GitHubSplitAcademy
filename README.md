# Split Academy iPhone app

This project is an iPhone app that combines the existing Split Academy web experience with native QR scanning.

## Current app shape

- SwiftUI provides the app tabs.
- WKWebView loads the existing Split Academy home and registration pages.
- AVFoundation provides the camera based QR scanner in the Evaluation tab.
- QR results open in the app only when they are HTTPS URLs on `splitacademy.root8tech.com`. Other QR contents are displayed as text and are not opened.

## API boundary

No application API endpoint or QR payload contract is defined in this repository. The app therefore keeps the current website integration and does not invent API routes, credentials, or data mappings. An API backed evaluation flow can be added once the owner supplies the documented endpoint and payload format.

## Run on iPhone

Open `Split Academy.xcodeproj` in Xcode on a Mac, select the `Split Academy` app scheme and a connected iPhone, choose a development signing team, then build and run. Camera scanning should be tested on a physical iPhone; simulator camera behavior is not representative.

The repository update is source only. It does not publish an App Store build or deploy any website.
