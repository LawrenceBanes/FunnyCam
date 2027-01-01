# FunnyCam

iPhone staging prototype using Snap Camera Kit. Adult testing only. This branch replaces the original sticker renderer with Snap’s camera, Lens carousel and capture UI.

1. Build with Xcode or sign the unsigned IPA from Actions for your device.
2. In My Lenses, open the Camera Kit app and select iOS. Copy the Demo Lens Group ID and Staging API Token into the app on your device. Keep tokens out of the repository, issues and CI.
3. Tap Open camera and follow the permission and Snap consent prompts. Tap a Lens in the carousel. Tap the shutter for a photo or hold for video. The gear returns to setup.

The token is stored in the device Keychain and the group ID in app preferences. Camera Kit connects to Snap. Staging is watermarked and loads one Lens at a time from the configured group. Available effects depend on the group. This does not provide the full Snapchat catalog.

Before use by children in the US, complete [Snap’s under-13 requirements](https://developers.snap.com/camera-kit/app-review/terms-of-service-notice). This staging build does not implement that additional notice flow.
