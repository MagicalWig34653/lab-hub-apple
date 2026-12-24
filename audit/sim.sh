#!/bin/bash
# Audit walk (evidence only): iPhone ~390 pt, iPad ~820 pt, watch.
set -u
OUT="$RUNNER_TEMP/shots"; DD="$RUNNER_TEMP/dd"; mkdir -p "$OUT"
device() { xcrun simctl create "audit-$1" "$2"; }
PHONE=$(device phone "iPhone 17e"); PAD=$(device pad "iPad Air 11-inch (M4)"); WATCH=$(device watch "Apple Watch Series 12 (42mm)")
echo "phone=$PHONE pad=$PAD watch=$WATCH"
run() {
  local udid=$1 name=$2; shift 2
  TEST_RUNNER_AUDIT_OUT=$OUT TEST_RUNNER_AUDIT_DEVICE=$name \
    xcodebuild test-without-building -project LabHubApple.xcodeproj -scheme DocsIOS \
    -destination "platform=iOS Simulator,id=$udid" -derivedDataPath "$DD" -collect-test-diagnostics never \
    -parallel-testing-enabled NO "$@" > "$OUT/$name-test.log" 2>&1
  echo "$name exit=$?"; grep -E "Test Case .*(passed|failed)|error:" "$OUT/$name-test.log" | head -30
}
run "$PHONE" iphone
run "$PAD" ipad
xcrun simctl boot "$PHONE" 2>/dev/null; xcrun simctl bootstatus "$PHONE" >/dev/null
xcrun simctl ui "$PHONE" increase_contrast enabled
run "$PHONE" contrast -only-testing:DocsIOSUITests/AuditUITests/testLight -only-testing:DocsIOSUITests/AuditUITests/testDark
xcrun simctl shutdown "$PHONE"
xcrun simctl boot "$WATCH"; xcrun simctl bootstatus "$WATCH" >/dev/null
APP=$(find "$DD/Build/Products" -maxdepth 3 -path '*watchsimulator*' -name docs.app | head -1)
xcrun simctl install "$WATCH" "$APP"; xcrun simctl launch "$WATCH" de.linolaske.labhub.docs.watchkitapp; sleep 8
xcrun simctl io "$WATCH" screenshot "$OUT/watch-1-start.png"
xcrun simctl shutdown "$WATCH"
