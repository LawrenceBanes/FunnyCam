# FunnyCam

A private, face-tracked iPhone camera prototype. Tap multiple effects to layer them, tap again to remove them, and use Clear to reset. The shutter saves a still to Photos. No Snapchat account or network service is used.

## Build

Open FunnyCam.xcodeproj in Xcode on macOS. Select the FunnyCam target, choose your signing team and change the bundle identifier to one you own. Run on a physical iPhone with face tracking support. The deployment target is iOS 17. Grant camera and Photos add permission when prompted.

The simulator cannot validate the camera. A free Apple development team may require periodic re-signing. For Linux development, edit the source locally and build/sign on a Mac or authorized macOS CI runner. A Linux build cannot produce a signed iOS app.

## Prototype scope

There are 24 independently selectable effects. Several use simple 3D shapes and others use emoji textures attached to the tracked face. Layers may overlap, particularly when effects occupy the same facial region. Effects are positioned using approximate face coordinates. This prototype does not implement real facial mesh warping, video recording, a rear camera, or multi-face tracking. It is a starting point for testing on device.

The app uses ARKit and SceneKit, and requires a supported device. Apple's frameworks are subject to change. This source was checked for project structure on Linux; an Xcode build and physical-device test are still needed.

## GitHub Actions

The included .github/workflows/ios-build.yml builds an unsigned device IPA on a macOS runner. Put the *contents* of this directory at the repository root, including the hidden .github folder. Run “Build FunnyCam iOS” from the Actions tab or push a matching change. Download the FunnyCam-unsigned artifact after a successful run. The artifact contains an unsigned IPA that must be signed before installation. GitHub Actions availability and billing depend on the repository and account plan.
