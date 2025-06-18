#!/usr/bin/env bash

xcodebuild docbuild \
    -scheme Groove \
    -derivedDataPath Groove \
    -destination 'generic/platform=iOS'

$(xcrun --find docc) process-archive \
            transform-for-static-hosting Groove/Build/Products/Debug-iphoneos/Groove.doccarchive \
            --output-path docs \
            --hosting-base-path Groove

echo "<script>window.location.href += \"/documentation/groove\"</script>" > docs/index.html;
