# iOS App Store Release Runbook — `productive`

Status of this task: **local prep done; store submission BLOCKED on human-held credentials.**
Autonomous agent completed Deliverable 1 (version bump). Everything below the line
requires an Apple account, distribution signing assets, and/or your product & legal
decisions — surfaced per spec ("surface blockers instead").

## Project facts (verified)
- App dir: `productive_flutter/`
- Bundle id: `com.erluxman.productive`
- Team: `DWDHW483WG`
- iOS version/build source: `pubspec.yaml` → injected via `$(FLUTTER_BUILD_NAME)` / `$(FLUTTER_BUILD_NUMBER)`
- Toolchain present: `flutter`, `xcodebuild`, `xcrun`

## Done autonomously ✅
- [x] Bumped `version: 1.0.0+1` → `1.0.0+2` in `pubspec.yaml` (reflects into iOS automatically).
- [x] Committed on task branch.

---

## Blockers — you must do these (agent cannot; no creds in env)

### 0. Pre-flight signing (currently DEVELOPMENT, not distribution)
`ios/Runner.xcodeproj/project.pbxproj` has `CODE_SIGN_IDENTITY = "iPhone Developer"` +
`CODE_SIGN_STYLE = Automatic`. For App Store you need a **Apple Distribution** cert and an
**App Store** provisioning profile for `com.erluxman.productive` in the build keychain.
Verify:
```
security find-identity -v -p codesigning        # expect an "Apple Distribution" identity
```
(This command was denied by the sandbox during the agent run — run it yourself.)

### 1. Build the signed archive
```
cd productive_flutter
flutter build ipa --release
```
Output IPA: `build/ios/ipa/*.ipa`. If automatic signing can't resolve a distribution
profile, open `ios/Runner.xcworkspace` in Xcode and set the release signing there, or add an
`ios/exportOptions.plist` with `method: app-store`.

### 2. Upload to App Store Connect
Pick one (all need YOUR ASC credentials — never commit them):
```
# App Store Connect API key (recommended for CI):
xcrun altool --upload-app -f build/ios/ipa/*.ipa -t ios \
  --apiKey <KEY_ID> --apiIssuer <ISSUER_ID>     # AuthKey_<KEY_ID>.p8 in ~/.appstoreconnect/private_keys/
```
Or Apple **Transporter** app, or Xcode Organizer → Distribute App.
Wait for TestFlight processing to finish (email confirmation).

### 3. Store listing (App Store Connect web — your content decisions)
- App name, subtitle, description, keywords, promotional text
- Support URL, marketing URL
- Primary category, age rating
- Screenshots: 6.7" + 6.5" iPhone (+ iPad if iPad target shipped)

### 4. Compliance (your legal/product answers)
- Privacy policy URL (must be reachable)
- App Privacy data-collection questionnaire
- Export-compliance / encryption declaration
- Content rights + third-party licenses

### 5. Submit
- Attach build `1.0.0 (2)` to the new App Store version
- Submit for App Review → status "Waiting for Review"

## Guardrails honored
- No secrets committed. No product/UI/behavior changes. No review circumvention.
- No new CI pipeline introduced (none existed; adding Fastlane deferred — ask if wanted).
