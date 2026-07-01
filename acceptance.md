# Acceptance Criteria: Release to App Store

## Versioning
- [ ] `version` in `pubspec.yaml` bumped and follows semver (e.g. `1.2.0+45`)
- [ ] iOS build number is unique and greater than any build already in App Store Connect
- [ ] Version/build bump committed on the task branch

## Build & Signing
- [ ] `flutter build ipa --release` completes with no errors
- [ ] Archive is signed with the **distribution** certificate and provisioning profile (not development)
- [ ] Signing certificate and provisioning profile are valid and not expired
- [ ] No signing keys, API keys, or credentials added to the git repo

## Upload
- [ ] Archive uploaded to App Store Connect successfully
- [ ] Build finishes processing (no "Invalid Binary" / missing-compliance email)
- [ ] Build is selectable under the target App Store version

## Store Listing
- [ ] App name, subtitle, description, keywords, and promotional text filled
- [ ] Support URL and (if used) marketing URL provided and reachable
- [ ] Primary category and age rating set
- [ ] Screenshots present for every required device size

## Compliance
- [ ] Privacy policy URL set and reachable
- [ ] App Privacy data-collection questionnaire completed
- [ ] Export-compliance / encryption declaration answered
- [ ] Content rights and any third-party license requirements satisfied

## Submission
- [ ] Selected build attached to a new App Store version
- [ ] Version submitted for App Review (status: "Waiting for Review" or later)
- [ ] No unresolved blockers reported by App Store Connect

## Guardrails (must NOT happen)
- [ ] No product features, UI, or behavior changed to pass review
- [ ] No secrets committed to git history
- [ ] App Review guidelines not circumvented; any blocker surfaced rather than worked around
