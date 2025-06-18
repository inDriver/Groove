<p align="center">
  <img src="/Sources/Groove/Groove.docc/Resources/Media/groove_logo.gif" width="300" alt="Groove — fluent Core Animation DSL">
</p>

<h1 align="center">Groove</h1>
<p align="center">
  <em>Fluent, chainable Core Animation DSL for iOS & macOS (Swift + CAAnimation)</em>
</p>

<p align="center">
  <a href="https://swift.org"><img src="https://img.shields.io/badge/Swift-5.8%2B-orange.svg" /></a>
</p>

---

## ✨ Features

* Declarative **fluent syntax**  
  `layer.groove { $0.scale(to:1.2).then().rotate(degrees:45) }`
* **Parallel + sequential** composition out of the box
* Loops, delays, autoreverse, custom cubic-Bezier
* Pause, resume, stop & snap

## 🚀 Quick start

```swift
.package(url: "https://github.com/inDriver/Groove.git", from: "1.0.1")

import Groove

box.layer.groove {
    $0.scale(to: 1.5, duration: 0.6)
      .then()
      .rotate(degrees: -30, duration: 0.6)
      .autoreverse()
      .loop()
}.start()
```

## 📚 Documentation

* Full **DocC** tutorials in Sources/Documentation/ or [pages](https://indriver.github.io/Groove/documentation/groove/).
* Build with Product ▸ Build Documentation in Xcode 15+.
* API Reference generated automatically.
