# Judge Android starter

This is a Flutter port based on the SwiftUI source exported from Borel. It includes the Greek starter penalties, scoring, undo, athlete name, result screen, penalty editing and local persistence. The scoring board changes between two columns in portrait and three in landscape, and does not use a vertical scroll view.

## Build on GitHub Actions
1. Create a GitHub repository and upload these files to its root.
2. Open Actions and run `Build Judge Android APK`, or push to `main`.
3. Download the `Judge-Android-APK` artifact from the completed workflow.
4. Install the APK on the Android tablet, allowing installation from that source if Android asks.

This is a first port and needs testing on the target tablet. The penalty list is stored locally on the Android device. It does not sync automatically with the iPhone app.
