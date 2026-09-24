# ``Groove``

A lightweight, fluent **Domain‑Specific Language** for building Core‑Animation
sequences in a single chain of calls.

Groove lets you describe parallel and sequential effects, repeat/auto‑reverse loops, and timeline control (start / pause / resume / snap‑to‑final) with just a few readable methods.

```swift
layer.groove {
    $0.fade(from: 1, to: 0, duration: 0.3)
      .then()
      .moveY(by: -30, duration: 0.5)
      .autoreverse()
      .loop()
}.start()
```

## Features

- Fluent builder – each effect returns the same Expression instance.
- Parallel / serial – use Expression/then() and Expression/wait(_:) to control timing.
- Reusable DSL – no subclassing or CAAnimation boilerplate.
- Runtime control via Sequencer (pause / resume / stopAndSnap).

## Core Components

- ``Term``
- ``Expression``
- ``Sequencer``
- ``Property``
- ``TimingFunction``

## Effect Builders

- ``Expression/fade(from:to:duration:curve:)``
- ``Expression/scale(from:to:duration:curve:)``
- ``Expression/width(from:to:duration:curve:)``
- ``Expression/height(from:to:duration:curve:)``
- ``Expression/moveX(by:from:duration:curve:)``
- ``Expression/moveX(from:to:duration:curve:)``
- ``Expression/moveY(by:from:duration:curve:)``
- ``Expression/moveY(from:to:duration:curve:)``
- ``Expression/rotate(by:from:duration:curve:)``
- ``Expression/rotate(degrees:from:duration:curve:)``
- ``Expression/color(from:to:duration:curve:)``
- ``Expression/corner(from:to:duration:curve:)``

## Chain Modifiers

- ``Expression/then()``
- ``Expression/wait(_:)``
- ``Expression/loop(with:)``
- ``Expression/loop()``
- ``Expression/autoreverse(_:)``

## Timeline Control

- ``Sequencer/start()``
- ``Sequencer/pause()``
- ``Sequencer/resume()``
- ``Sequencer/stopAndSnap()``
