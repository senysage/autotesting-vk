#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."
results=${RESULTS_DIR:-"$PWD/artifacts"}
mkdir -p "$results"
run=$(mktemp -d "$results/run-XXXXXX")
echo "Results: $run"

runtime=$(xcrun simctl list runtimes available -j | python3 -c '
import json, sys
ios = [r for r in json.load(sys.stdin)["runtimes"] if r["name"].startswith("iOS ")]
if not ios:
    sys.exit("Install an iOS Simulator runtime in Xcode > Settings > Components")
print(max(ios, key=lambda r: tuple(map(int, r["version"].split("."))))["identifier"])
')

device=$(xcrun simctl create "Calculator-$$" com.apple.CoreSimulator.SimDeviceType.iPhone-15 "$runtime")

cleanup() {
    xcrun simctl shutdown "$device" 2>/dev/null || true
    xcrun simctl delete "$device"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

xcrun simctl bootstatus "$device" -b 2>&1 | tee "$run/boot.log"

if ! xcrun simctl spawn "$device" defaults read NSGlobalDomain AppleLanguages 2>/dev/null | sed -n '2p' | grep -Eq '^[[:space:]]*"?en(-|")'; then
    xcrun simctl spawn "$device" defaults write NSGlobalDomain AppleLanguages -array en-US
    xcrun simctl shutdown "$device"
    xcrun simctl bootstatus "$device" -b 2>&1 | tee -a "$run/boot.log"
fi

status=0
xcodebuild test -project Calculator.xcodeproj -scheme Calculator \
    -destination "platform=iOS Simulator,id=$device" \
    -derivedDataPath "$PWD/DerivedData" \
    -testLanguage en -testRegion US \
    -parallel-testing-enabled NO -test-timeouts-enabled YES \
    -default-test-execution-time-allowance 90 \
    -resultBundlePath "$run/Calculator.xcresult" 2>&1 | tee "$run/tests.log" || status=$?

if [[ -d "$run/Calculator.xcresult" ]]; then
    xcrun xcresulttool export attachments --path "$run/Calculator.xcresult" --output-path "$run/screenshots"
    echo "Screenshots: $run/screenshots"
fi
exit "$status"
