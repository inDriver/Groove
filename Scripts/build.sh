#!/usr/bin/env bash

set -o pipefail && xcodebuild \
    -workspace ../.swiftpm/xcode/package.xcworkspace \
    -scheme Groove \
    -destination 'generic/platform=iOS'
