# Spec: Release to App Store

## Context
`productive` is a Flutter app (`productive_flutter/`) with an iOS target (`ios/`). This
task ships a production build to the **Apple App Store** via App Store Connect. Scope is
the release process and its gating artifacts — not new product features.

## Intent
Take the current app state and produce a store-ready iOS release: a signed, versioned
build uploaded to App Store Connect, with all required metadata and compliance in place,
submitted for App Review.

## Deliverables
1. **Versioned build** — `version` + `build number` bumped in `pubspec.yaml` (and reflected
   in the iOS project). Build number strictly greater than any previously uploaded build.
2. **Signed archive** — Release IPA built against the distribution signing identity and
   provisioning profile, exported for App Store distribution.
3. **Upload** — Archive uploaded to App Store Connect (TestFlight processing succeeds).
4. **Store listing metadata** — App name, subtitle, description, keywords, promotional
   text, support URL, marketing URL, category, and age rating.
5. **Screenshots** — Required device sizes (min: 6.7" and 6.5" iPhone; iPad if the app
   ships an iPad target) rendered from the current UI.
6. **Compliance** — Privacy policy URL, App Privacy "data collection" questionnaire, and
   export-compliance (encryption) declaration completed.
7. **Submission** — Release submitted for App Review against the uploaded build.

## Approach
- Pre-flight: confirm bundle identifier, team, distribution certificate, and provisioning
  profile are valid and not expired.
- Bump version/build; commit the bump on the task branch.
- Build release archive (`flutter build ipa --release`), export, and upload
  (Transporter / `xcrun altool` / Fastlane — whichever the repo already uses).
- Verify the build appears in App Store Connect and finishes processing.
- Attach build to a new App Store version; fill metadata, screenshots, and compliance.
- Submit for review.

## Constraints
- Do **not** alter product behavior, features, or UI to pass review — surface blockers instead.
- Build number must be unique and monotonically increasing.
- No secrets (signing keys, App Store Connect API keys, passwords) committed to git.
- Follow Apple's current App Store Review Guidelines; do not attempt to circumvent them.
- Reuse existing release tooling/config if present; do not introduce a new pipeline
  unless none exists.

## Assumptions (confirm before build)
- An Apple Developer Program account and an App Store Connect app record already exist for
  this bundle identifier.
- Distribution signing assets are available in the build environment.
- Legal artifacts (privacy policy URL, support URL) exist or can be provided.

## Out of Scope
- New features, bug fixes, or design changes.
- Android / Play Store release (separate target).
- Phased rollout tuning, A/B test setup, or post-launch marketing.
- Automating the release pipeline (CI signing) beyond what already exists.
