# ARKit try to wear glasses, lipstick, eye lenses, and a mustache

<a href="https://docs.swift.org/swift-book/" target="_blank"><img src="https://img.shields.io/badge/swift-5-brightgreen"></a>
<a href="https://developer.apple.com/ios/" target="_blank"><img src="https://img.shields.io/badge/platform-iOS%2017%2B-red"></a>
<a href="https://developer.apple.com/augmented-reality/arkit/" target="_blank"><img src="https://img.shields.io/badge/ARKit-face%20tracking-blue"></a>
<a href="LICENSE"><img src="https://img.shields.io/badge/licence-MIT-orange"></a>
<p></p>

This repository uses Apple's ARKit framework to let users try on glasses, lipstick, eye lenses and a mustache virtually. It uses face tracking to place each item on the user's face in real time, so they can see how different styles look on them. It includes code and resources for face tracking, rendering glasses 👓, lipstick 💄, eye lenses 👀 and mustache 👨🏻 models on the face, and an easy interface for browsing the options.

## Preview

| Glasses | Lenses | Mustache | Lipstick |
| :------ | :----- | :------- | :------- |
| <video src="https://github.com/user-attachments/assets/17142792-14f9-4191-b983-f0335957dbba" width="300"/> | <video src="https://github.com/user-attachments/assets/dac8294b-525f-424d-ab7c-dad2357397ff" width="300"/> | <video src="https://github.com/user-attachments/assets/6d3a959f-0016-4bba-9a9e-1b2665e03b91" width="300"/> | <video src="https://github.com/user-attachments/assets/95532958-9734-4099-8bf0-0720a1b910c2" width="300"/> |

## Projects

| Project | What it does | Highlights |
| :------ | :----------- | :--------- |
| **ARKitWearGlassesOnFace** | Try on 9 pairs of glasses | Wink your left eye to open the glasses picker and your right eye for fit controls; raise your eyebrows for a random pair; nudge position, depth and size |
| **ARKitEyeLens** | Coloured contact lenses | Lens images follow `ARFaceAnchor.leftEyeTransform` / `rightEyeTransform` as your eyes move |
| **ARLipStickOnLips** | 10+ lipstick shades | A lip-shaped texture on `ARSCNFaceGeometry`, tinted with a multiply material; shades loaded from JSON |
| **ARKitMustache** | Three mustache styles | SceneKit `.scn` models attached to the face node, switched with a segmented control |

Each folder is a separate Xcode project. Open the `.xcodeproj` and run it on a device.

## Requirements ⚙️
- Xcode 16 or later
- iOS 17 or later
- An iPhone or iPad with a **TrueDepth camera** (Face ID). The apps show a message on devices without one.

For supported face-tracking features, see Apple's [ARFaceAnchor documentation](https://developer.apple.com/documentation/arkit/arfaceanchor/blendshapelocation).

## Recent updates 🛠
- Replaced the deprecated `NSCollectionLayoutGroup.horizontal(layoutSize:subitem:count:)` with `repeatingSubitem:` and the deprecated `Scanner.scanHexInt64(_:)` with direct hex parsing. All four projects now build with no warnings on the latest Xcode.
- **Glasses:** wink and eyebrow gestures fire once per gesture instead of every frame (holding a wink used to make the panel flicker), and tracking is limited to one face because there's one glasses model.
- **Eye lenses:** no longer crashes on devices without a TrueDepth camera, and lens images load with `UIImage(named:)` instead of `#imageLiteral` with a variable.
- **Lipstick:** tracks one face, so the selected shade always applies to the visible mask; removed a force unwrap.
- **Mustache:** the `.scn` scene loads once and is cloned per style; the AR session now pauses when the screen goes away.
- Deployment target raised to iOS 17 across all projects.

## Overview 📕
Augmented reality lets users interact with virtual 3D content in the real world. A convincing AR experience needs thoughtful interface design, accurate face tracking and well-designed 3D assets. Use these examples to explore ARKit face-tracking techniques and build immersive, intuitive virtual try-on experiences.

## Author
**Piyush Selarka**. Portfolio: https://pishselarka.github.io/

## License
MIT. See [LICENSE](LICENSE).
