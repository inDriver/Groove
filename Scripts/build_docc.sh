#!/usr/bin/env bash

xcodebuild docbuild \
    -scheme Groove \
    -derivedDataPath /tmp/docbuild/groove \
    -destination 'generic/platform=iOS'

$(xcrun --find docc) process-archive \
            transform-for-static-hosting /tmp/docbuild/groove/Build/Products/Debug-iphoneos/Groove.doccarchive \
            --output-path docs \
            --hosting-base-path Groove

echo "<script>window.location.href += \"/documentation/groove\"</script>" > docs/index.html
