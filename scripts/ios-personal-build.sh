#!/usr/bin/env bash
# Build a local IPA for AltStore Classic to sign and install.
set -euo pipefail
umask 077

cd "$(dirname "$0")/.."
root="$(pwd -P)"
out="$root/build/ios-personal"
sdk="$(xcrun --sdk iphoneos --show-sdk-version)"
if ! awk -F. '{ exit !($1 > 27 || ($1 == 27 && $2 >= 1)) }' <<<"$sdk"; then
  echo "Conduit needs the iOS 27.1 SDK or newer. Selected SDK: $sdk." >&2
  exit 1
fi

xcodegen generate --quiet --spec scripts/ios-personal/project.yml --project-root . --project .
mkdir -p "$out"
echo "Building Conduit Personal. Log: $out/build.log"
if ! xcodebuild build \
    -project ConduitPersonal.xcodeproj \
    -scheme Conduit \
    -configuration Debug \
    -destination 'generic/platform=iOS' \
    -derivedDataPath "$out/DerivedData" \
    CODE_SIGNING_ALLOWED=NO \
    ENABLE_DEBUG_DYLIB=NO \
    DEBUG_INFORMATION_FORMAT=dwarf \
    CURRENT_PROJECT_VERSION="$(date -u +%Y%m%d%H%M)" \
    >"$out/build.log" 2>&1; then
  grep -E 'error:|BUILD FAILED' "$out/build.log" | tail -30 >&2 || true
  exit 1
fi

app="$out/DerivedData/Build/Products/Debug-iphoneos/Conduit Personal.app"
test -x "$app/Conduit Personal"
test ! -e "$app/PlugIns"
test ! -e "$app/Watch"
test ! -e "$app/embedded.mobileprovision"

staging="$(mktemp -d "$out/package.XXXXXX")"
trap 'rm -rf "$staging"' EXIT
mkdir "$staging/Payload"
/usr/bin/ditto "$app" "$staging/Payload/Conduit Personal.app"
/usr/bin/ditto -c -k --norsrc --keepParent "$staging/Payload" "$staging/Conduit-Personal.ipa"
mv -f "$staging/Conduit-Personal.ipa" "$out/Conduit-Personal.ipa"
echo "Built $out/Conduit-Personal.ipa"
