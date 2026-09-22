<p align="center">
  <img src="https://raw.githubusercontent.com/inDriver/Groove/main/Sources/Groove/Groove.docc/Resources/Media/groove_logo.gif" width="320" alt="Groove, a fluent Core Animation DSL for Swift">
</p>

<h1 align="center">Groove</h1>

<p align="center">
  <strong>Core Animation sequences in one readable chain.</strong><br>
  A small, dependency-free DSL for animating <code>CALayer</code> in UIKit.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Swift-5.8%2B-orange.svg" alt="Swift 5.8+">
  <img src="https://img.shields.io/badge/platform-iOS%2015%2B-lightgrey.svg" alt="iOS 15+">
  <img src="https://img.shields.io/badge/SPM-compatible-brightgreen.svg" alt="SPM compatible">
  <img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT license">
</p>

---

## Why Groove

UIKit has no built-in way to describe a *sequence* of layer animations. To run three steps back to
back you build three `CABasicAnimation` objects, work out each `beginTime` by hand, collect them in a
`CAAnimationGroup`, and wrap the result in a `CATransaction` to get a completion callback.

Scale up, then rotate, then slide up, with a completion handler:

<table>
<tr><th width="50%">Core Animation</th><th width="50%">Groove</th></tr>
<tr valign="top">
<td>

```swift
let scale = CABasicAnimation(
    keyPath: "transform.scale")
scale.fromValue = 1.0
scale.toValue   = 1.5
scale.duration  = 1
scale.beginTime = 0

let rotate = CABasicAnimation(
    keyPath: "transform.rotation.z")
rotate.fromValue = 0
rotate.toValue   = -CGFloat.pi / 4
rotate.duration  = 1
rotate.beginTime = 1

let move = CABasicAnimation(
    keyPath: "position.y")
move.fromValue = layer.position.y
move.toValue   = layer.position.y - 60
move.duration  = 1
move.beginTime = 2

let group = CAAnimationGroup()
group.animations = [scale, rotate, move]
group.duration = 3
group.fillMode = .forwards
group.isRemovedOnCompletion = false

CATransaction.begin()
CATransaction.setCompletionBlock {
    print("done")
}
layer.add(group, forKey: "sequence")
CATransaction.commit()
```

</td>
<td>

```swift
box.layer.groove {
    $0.scale(to: 1.5, duration: 1)
      .then()
      .rotate(degrees: -45, duration: 1)
      .then()
      .moveY(by: -60, duration: 1)
}
.onComplete { print("done") }
.start()
```

<br>

28 lines become 8. No `beginTime` arithmetic,
no `CATransaction`, no string key paths.
The chain can still be paused, resumed
and stopped at runtime.

</td>
</tr>
</table>

## See it

| Sequential | Parallel | Auto-reverse loop |
|:---:|:---:|:---:|
| <img src="https://raw.githubusercontent.com/inDriver/Groove/main/Sources/Groove/Groove.docc/Resources/Media/01-basic-02-04.gif" width="200"> | <img src="https://raw.githubusercontent.com/inDriver/Groove/main/Sources/Groove/Groove.docc/Resources/Media/01-effects-03-01.gif" width="200"> | <img src="https://raw.githubusercontent.com/inDriver/Groove/main/Sources/Groove/Groove.docc/Resources/Media/01-effects-03-03.gif" width="200"> |
| `.then()` chains steps<br>back to back | calls without `.then()`<br>run together | `.autoreverse().loop()` |

## Install

### Swift Package Manager

In Xcode, choose **File ▸ Add Package Dependencies…** and paste `https://github.com/inDriver/Groove.git`

Or add it to `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/inDriver/Groove.git", from: "1.0.1")
]
```

Then `import Groove`.

## Usage

Every chain starts from a layer and ends with `.start()`:

```swift
import Groove

view.layer.groove { $0.fade(to: 0, duration: 0.3) }.start()
```

### Sequential and parallel steps

Calls stack into the same step until you call `.then()`. Everything inside one step runs at the same
time.

```swift
card.layer.groove {
    $0.fade(to: 1, duration: 0.4)          // these two
      .moveY(by: -20, duration: 0.4)       // run together
      .then()                              // barrier
      .corner(to: 16, duration: 0.2)       // runs after
}.start()
```

### Timing

```swift
badge.layer.groove {
    $0.scale(to: 1.2, duration: 0.15)
      .wait(0.5)                    // pause between steps
      .then()
      .scale(to: 1.0, duration: 0.15, curve: .cubicBezier([0.34, 1.56, 0.64, 1]))
}.start()
```

### Loops

```swift
spinner.layer.groove {
    $0.rotate(degrees: 360, duration: 1, curve: .linear).loop()
}.start()

pulse.layer.groove {
    $0.scale(to: 1.1, duration: 0.4).autoreverse().loop(with: 3)
}.start()
```

### Runtime control

`groove { }` returns a `Sequencer` you can keep a reference to:

```swift
let sequence = hero.layer.groove {
    $0.moveX(by: 200, duration: 2)
}

sequence.start()
sequence.pause()         // freeze in place
sequence.resume()        // pick up where it left off
sequence.stopAndSnap()   // stop, keep the on-screen values
```

## API at a glance

Every effect takes `duration:` plus an optional `curve:` and `from:`.

| Effect | Animates |
|---|---|
| `fade(to:)` | opacity |
| `moveX(by:)` / `moveX(to:)` | relative or absolute X |
| `moveY(by:)` / `moveY(to:)` | relative or absolute Y |
| `rotate(degrees:)` / `rotate(by:)` | degrees or radians, around Z |
| `scale(to:)` | uniform scale |
| `width(to:)` / `height(to:)` | bounds size |
| `color(to:)` | background color |
| `corner(to:)` | corner radius |

**Chaining:** `then()`, `wait(_:)`, `loop()`, `loop(with:)`, `autoreverse(_:)`

**Curves:** `.linear`, `.easeIn`, `.easeOut`, `.easeInOut`, `.cubicBezier(_:)`

**Control:** `start()`, `pause()`, `resume()`, `stopAndSnap()`, `onComplete(_:)`

Start values come from the layer's presentation layer. A chain started while the layer is already
animating picks up from where the layer currently appears, not from its model value.

## When not to use Groove

Groove is for UIKit code that animates `CALayer` directly and needs several steps to run in order or
together. It is a poor fit in these cases:

- **You are writing SwiftUI.** `withAnimation`, `.phaseAnimator` and `KeyframeAnimator` already cover
  this.
- **You need spring or physics-based motion.** Groove builds on `CABasicAnimation` and timing curves
  only. Use [Motion](https://github.com/b3ll/Motion) or `UIViewPropertyAnimator` instead.
- **You are playing designer-authored motion.** [Lottie](https://github.com/airbnb/lottie-ios) is the
  right tool for After Effects handoff.
- **It is one animation on one property.** `UIView.animate` already does that.

## Requirements

| | |
|---|---|
| Swift | 5.8+ |
| Platforms | iOS 15+ |
| Dependencies | none |

## Documentation

The [API reference and tutorials](https://indriver.github.io/Groove/documentation/groove/) are built
with DocC.

To read them locally, open the package in Xcode 15+ and choose **Product ▸ Build Documentation**.

## Contributing

Issues and pull requests are welcome. [CONTRIBUTING.md](CONTRIBUTING.md) covers how to build, test and
propose changes.

## License

Groove is released under the MIT License. See [LICENSE](LICENSE).

<p align="center"><sub>Built and maintained by the iOS team at <a href="https://indrive.com">inDrive</a>.</sub></p>
