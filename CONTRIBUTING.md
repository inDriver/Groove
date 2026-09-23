# Contributing to Groove

Thanks for taking the time to contribute. Groove is a small library, so the process is light.

## Ways to help

- **Report a bug.** Open an issue with the smallest chain that reproduces it.
- **Request an effect.** Groove covers a fixed set of `CALayer` key paths. If one you need is
  missing, open an issue describing the animation you are trying to build.
- **Improve the docs.** The DocC catalog in `Sources/Groove/Groove.docc` is as much of the product
  as the code is.

## Getting set up

```bash
git clone https://github.com/inDriver/Groove.git
cd Groove
swift build
```

Xcode 15+ is required to run the tests and build the documentation catalog. Open `Package.swift` in
Xcode, or run:

```bash
xcodebuild test -scheme Groove -destination 'platform=iOS Simulator,name=iPhone 16'
```

## Making a change

1. Branch from `main`, for example `feature/my-change`.
2. Add or update tests in `Tests/GrooveTests`. The tests assert on the recorded timeline (`[Group]`)
   and on the resulting `CAAnimationGroup`, so most behaviour can be tested with a plain `CALayer`
   and no running simulator.
3. Add DocC comments to any new public API, including a short `### Example` block. Every public
   symbol in Groove is documented, so please keep it that way.
4. Open a pull request. CI builds for iOS and runs the test suite.

## Adding a new effect

Most new effects follow the same three steps:

1. Add the key path to `Property` in `Sources/Groove/Property.swift`.
2. Add a builder method to `Expression` that constructs a `Term` and calls `add(_:)`. Read the start
   value from the presentation layer with `current(for:default:)` so that chains started mid-flight
   behave correctly.
3. List the new symbol under **Effect Builders** in `Sources/Groove/Groove.docc/Groove.md`.

## Style

Match the surrounding code. Groove uses `// MARK:` section headers, full sentences in doc comments,
and named constants such as `.zero` and `.max` where they read better than literals.

## Scope

Groove stays a thin, dependency-free layer over Core Animation. Proposals that add dependencies, a
rendering engine or a physics solver are probably out of scope. Open an issue before writing the
code and we can talk it through.
