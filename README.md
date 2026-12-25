<p align="center">
  <img src="docs/banner.jpg" alt="Four postcards, burning, rippling, washed away by a wave and closing in a circle" width="100%">
</p>

<p align="center">
  <a href="https://github.com/halilozel1903/ShaderTransitions/actions/workflows/ci.yml"><img src="https://github.com/halilozel1903/ShaderTransitions/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <img src="https://img.shields.io/badge/Swift-6.2-F05138?logo=swift&logoColor=white" alt="Swift 6.2">
  <img src="https://img.shields.io/badge/iOS%20%7C%20iPadOS-17%2B-000000?logo=apple&logoColor=white" alt="iOS and iPadOS 17 or newer">
  <img src="https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white" alt="macOS 14 or newer">
  <img src="https://img.shields.io/badge/SwiftPM-compatible-brightgreen" alt="Swift Package Manager">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue" alt="MIT License"></a>
</p>

**ShaderTransitions** adds eight transitions to SwiftUI that Metal draws: views burn away, ripple, fall apart into blocks, go down a drain or are washed off by a wave. They are used like any other transition. You don't have to write a shader, but you can bring your own.

```swift
if isShown {
    Card()
        .transition(.dissolve())
}
```

## Screenshots

CI captures these from the example app on an iPhone and an iPad simulator. The transitions are held still at 45 percent. Every picture turns into another one, and all of them were drawn for the example.

| All eight on an iPad |
| :---: |
| <img src="docs/screenshots/ipad-effects.png" alt="Eight postcards in a grid, each halfway through another transition" width="820"> |

| Effects | A card on its way out |
| :---: | :---: |
| <img src="docs/screenshots/iphone-effects.png" alt="The same grid on an iPhone, with a slider for the progress" width="300"> | <img src="docs/screenshots/iphone-card.png" alt="A lighthouse burning away over a desert" width="300"> |

## The transitions

| Transition | What happens | Options |
| --- | --- | --- |
| `.dissolve()` | Burns away in the shape of clouds, with a glowing edge | `glow`, `edgeWidth`, `scale` |
| `.ripple()` | A ring runs outward like a drop in water, and takes the view with it | `from`, `amplitude`, `wavelength` |
| `.pixelate()` | Turns into blocks that grow, and then drop out one by one | `blockSize` |
| `.swirl()` | Goes down a drain | `around`, `turns` |
| `.glitch()` | Tears into bands with their colors apart | `strength`, `bandHeight` |
| `.iris()` | Closes to a point in a circle, like an old film | `to`, `softness`, `ringWidth`, `ringColor` |
| `.blinds()` | Turns away in slats, one after the other | `count`, `angle` |
| `.wave()` | Is washed off by a wave from one side | `angle`, `amplitude`, `wavelength` |

- **Both ways.** The same transition brings a view in and takes it out.
- **Follows a finger.** `shaderTransition(_:progress:)` holds a view anywhere in between, for a drag, a scroll or a slider.
- **Reduce Motion.** SwiftUI fades the view instead when the setting is on.
- **Costs nothing at rest.** The shader only runs while the view comes or goes.

## Installation

In Xcode, choose **File > Add Package Dependencies** and enter:

```
https://github.com/halilozel1903/ShaderTransitions
```

Or add it to `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/halilozel1903/ShaderTransitions", from: "1.0.0")
]
```

Since Xcode 26, the Metal compiler is a separate download. Xcode offers it when you build a shader for the first time, or run `xcodebuild -downloadComponent MetalToolchain`.

## Usage

**Show and hide**

```swift
import ShaderTransitions

VStack {
    Button("Toggle") {
        withAnimation(.easeInOut(duration: 0.9)) { isShown.toggle() }
    }
    if isShown {
        Card()
            .transition(.dissolve(glow: .cyan))
    }
}
```

**One in, another out**

```swift
Banner()
    .transition(.asymmetric(insertion: .iris(), removal: .ripple(from: .bottom)))
```

**From one picture to the next**

The old picture leaves on top of the new one, which is there in full.

```swift
ZStack {
    Image(pictures[index])
        .id(index)
        .zIndex(-Double(index))
        .transition(.asymmetric(insertion: .identity, removal: .wave()))
}
.onTapGesture {
    withAnimation(.easeInOut(duration: 1.2)) { index += 1 }
}
```

**Under a finger**

```swift
Cover()
    .shaderTransition(.iris(to: .bottom), progress: dragged / height)
    .gesture(
        DragGesture()
            .onChanged { dragged = $0.translation.height }
            .onEnded { _ in withAnimation { dragged = 0 } }
    )
```

**A shader of your own**

Write a layer effect that takes the bounds and a progress. At 0 it shows the view as it is, at 1 it shows nothing.

```metal
[[ stitchable ]] half4 slideAway(float2 position, SwiftUI::Layer layer, float4 bounds, float progress) {
    return layer.sample(position - float2(bounds.z * progress, 0));
}
```

```swift
extension Transition where Self == ShaderTransition {
    static var slideAway: ShaderTransition {
        ShaderTransition(maxSampleOffset: CGSize(width: 1000, height: 0)) { progress in
            ShaderLibrary.slideAway(.boundingRect, .float(progress))
        }
    }
}
```

## Good to know

- Metal effects work on what SwiftUI draws itself. Views from UIKit and AppKit, such as maps, web pages and videos, can't be drawn through a shader.
- The shader sees the frame of the view. What reaches out of it, like a shadow, is cut off while the transition runs. Put the shadow on a view around it.
- `.glitch()` flickers. Keep it short, and don't use it for something that people see all the time.

## Example app

Open `Example` and run `xcodegen generate`, then run the **PostcardsDemo** scheme. It has all transitions side by side with a slider, a stack of postcards to pull away, and rows that come and go.

## License

MIT, see [LICENSE](LICENSE).
