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
# XCUIDevice.appearance does not stick on a simulator that xcodebuild boots itself: boot first and set it with simctl.
dark() {
  local udid=$1 name=$2
  xcrun simctl boot "$udid"; xcrun simctl bootstatus "$udid" >/dev/null
  xcrun simctl ui "$udid" appearance dark; echo "$name appearance=$(xcrun simctl ui "$udid" appearance)"
  run "$udid" "$name" -only-testing:DocsIOSUITests/AuditUITests/testDarkOnly -retry-tests-on-failure -test-iterations 2
  xcrun simctl shutdown "$udid"
}
dark "$PHONE" iphone
dark "$PAD" ipad
