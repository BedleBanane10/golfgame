#!/usr/bin/env bash
# Run only on an approved ephemeral macOS runner in the protected environment.
set -euo pipefail
umask 077
: "${APPLE_TEAM_ID:?}" "${APPLE_BUNDLE_ID:?}" "${SIGN_P12:?}" "${SIGN_PASSWORD:?}" "${STORE_PROFILE:?}"
work=$(mktemp -d)
keychain="$work/signing.keychain-db"
profile_path=''
cleanup() {
  security delete-keychain "$keychain" >/dev/null 2>&1 || true
  if [[ -n "$profile_path" ]]; then rm -f "$profile_path"; fi
  rm -rf "$work"
}
trap cleanup EXIT
password=$(openssl rand -hex 32)
printf '%s' "$SIGN_P12" | base64 -D > "$work/cert.p12"
printf '%s' "$STORE_PROFILE" | base64 -D > "$work/profile.mobileprovision"
security create-keychain -p "$password" "$keychain"
security unlock-keychain -p "$password" "$keychain"
security set-keychain-settings -lut 3600 "$keychain"
security import "$work/cert.p12" -k "$keychain" -P "$SIGN_PASSWORD" -T /usr/bin/codesign -T /usr/bin/security
security set-key-partition-list -S apple-tool:,apple: -s -k "$password" "$keychain" >/dev/null
security list-keychains -d user -s "$keychain" login.keychain-db
security cms -D -i "$work/profile.mobileprovision" > "$work/profile.plist"
uuid=$(/usr/libexec/PlistBuddy -c 'Print :UUID' "$work/profile.plist")
[[ "$uuid" =~ ^[0-9A-Fa-f-]{36}$ ]]
profile_dir="$HOME/Library/Developer/Xcode/UserData/Provisioning Profiles"
mkdir -p "$profile_dir"
profile_path="$profile_dir/$uuid.mobileprovision"
cp "$work/profile.mobileprovision" "$profile_path"
python3 - "$work" <<'PY'
import datetime, os, pathlib, plistlib, sys
root = pathlib.Path(sys.argv[1])
profile = plistlib.loads((root / 'profile.plist').read_bytes())
team, bundle = os.environ['APPLE_TEAM_ID'], os.environ['APPLE_BUNDLE_ID']
ent = profile['Entitlements']
if (team not in profile['TeamIdentifier'] or ent.get('application-identifier') != profile['ApplicationIdentifierPrefix'][0] + '.' + bundle
    or ent.get('get-task-allow') or 'ProvisionedDevices' in profile or profile.get('ProvisionsAllDevices')
    or profile['ExpirationDate'] <= datetime.datetime.now(datetime.timezone.utc).replace(tzinfo=None)):
    raise ValueError('Supply a current App Store distribution profile for this team and bundle.')
options = dict(method='app-store-connect', teamID=team, signingStyle='manual',
               provisioningProfiles={bundle:profile['UUID']}, manageAppVersionAndBuildNumber=False)
(root / 'export.plist').write_bytes(plistlib.dumps(options))
PY
python3 ci/godot.py export ios "$work/xcode"
xcodebuild -project "$work/xcode/Golf.xcodeproj" -scheme Golf -configuration Release \
  -destination 'generic/platform=iOS' -archivePath "$work/Golf.xcarchive" \
  CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY='Apple Distribution' DEVELOPMENT_TEAM="$APPLE_TEAM_ID" \
  PROVISIONING_PROFILE_SPECIFIER="$uuid" archive
xcodebuild -exportArchive -archivePath "$work/Golf.xcarchive" -exportPath "$work/export" -exportOptionsPlist "$work/export.plist"
ipas=("$work"/export/*.ipa)
[[ ${#ipas[@]} -eq 1 && -f "${ipas[0]}" ]]
mkdir -p dist/ios
cp "${ipas[0]}" dist/ios/Golf.ipa
unzip -q dist/ios/Golf.ipa -d "$work/check"
apps=("$work"/check/Payload/*.app)
[[ ${#apps[@]} -eq 1 ]]
codesign --verify --deep --strict "${apps[0]}"
[[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "${apps[0]}/Info.plist")" == "$APPLE_BUNDLE_ID" ]]
[[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "${apps[0]}/Info.plist")" == "$GITHUB_RUN_NUMBER" ]]
[[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "${apps[0]}/Info.plist")" == "$(python3 ci/godot.py version)" ]]
(cd dist/ios && shasum -a 256 Golf.ipa > SHA256SUMS)
cp CHANGELOG.md "docs/releases/$(python3 ci/godot.py version).md" dist/ios/
printf '%s\n' "$GITHUB_SHA" > dist/ios/commit.txt
