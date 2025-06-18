#!/usr/bin/env bash

# Exit on error
set -e

# Get simulator info
SIMULATOR_NAME="iPhone 13 mini"
RUNTIME_VERSION=$(xcrun simctl list runtimes | grep iOS | tail -1 | cut -d ' ' -f 2)

echo "🧪 Running tests on $SIMULATOR_NAME with iOS $RUNTIME_VERSION"

# Clean DerivedData
rm -rf ~/Library/Developer/Xcode/DerivedData/*

# Run tests with specific SDK
set -o pipefail && xcodebuild \
    clean test \
    -workspace .swiftpm/xcode/package.xcworkspace \
    -scheme Groove \
    -sdk iphonesimulator \
    -destination "platform=iOS Simulator,id=${SIMULATOR_UDID}" \
    -derivedDataPath ./DerivedData \
    ONLY_ACTIVE_ARCH=YES \
    -enableCodeCoverage YES \
    CODE_SIGN_IDENTITY="-" \
    CODE_SIGNING_REQUIRED=NO \
    CODE_SIGNING_ALLOWED=NO

# Check exit code
TEST_RESULT=$?
if [ $TEST_RESULT -eq 0 ]; then
    echo "✅ Tests completed successfully"
    exit 0
else
    echo "❌ Tests failed with exit code $TEST_RESULT"
    exit $TEST_RESULT
fi
