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
ONLY="-only-testing:DocsIOSUITests/AuditUITests/testDarkStates -only-testing:DocsIOSUITests/AuditUITests/testAccessibilityAudit"
run "$PHONE" iphone $ONLY -retry-tests-on-failure -test-iterations 2
run "$PAD" ipad $ONLY -retry-tests-on-failure -test-iterations 2
xcrun simctl boot "$WATCH"; xcrun simctl bootstatus "$WATCH" >/dev/null
APP=$(find "$DD/Build/Products" -maxdepth 3 -path '*watchsimulator*' -name docs.app | head -1)
xcrun simctl install "$WATCH" "$APP"
xcrun simctl ui "$WATCH" content_size accessibility-extra-extra-extra-large || echo "watch content_size not supported"
xcrun simctl launch "$WATCH" de.linolaske.labhub.docs.watchkitapp; sleep 8
xcrun simctl io "$WATCH" screenshot "$OUT/watch-2-large-text.png"
xcrun simctl shutdown "$WATCH"
