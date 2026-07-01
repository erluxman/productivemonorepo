# Password Reset — Firebase & Platform Setup

The in-app password reset flow relies on Firebase Auth's oobCode (out-of-band
code) delivered by the password-reset email. To keep the user in-app instead of
the Firebase-hosted web page, the reset link must open the app via a deep link.

The app-side routing is implemented (`DeepLinkHandler` →
`ResetPasswordScreen`). The steps below are the **manual** configuration
required to actually deliver links to the app.

## 1. Firebase Console — email template

1. Firebase Console → **Authentication → Templates → Password reset**.
2. Click the pencil to customize.
3. Set the **Action URL** to the app's deep link domain. This must match
   `AppConfig.resetPasswordRedirectUrl`
   (`https://productive-78c0e.firebaseapp.com/__/auth/action` by default, or a
   custom domain you own).

The email link will then carry `?mode=resetPassword&oobCode=XXXXX`, which
`DeepLinkHandler.handleUrl` parses.

## 2. iOS — Associated Domains

1. In Xcode, enable the **Associated Domains** capability.
2. Add `applinks:productive-78c0e.firebaseapp.com` (or your custom domain).
3. Ensure the domain serves a valid `apple-app-site-association` (AASA) file.

## 3. Android — App Links

1. Add an intent filter for the action URL host in `AndroidManifest.xml`:

   ```xml
   <intent-filter android:autoVerify="true">
     <action android:name="android.intent.action.VIEW" />
     <category android:name="android.intent.category.DEFAULT" />
     <category android:name="android.intent.category.BROWSABLE" />
     <data android:scheme="https"
           android:host="productive-78c0e.firebaseapp.com" />
   </intent-filter>
   ```

2. Publish `assetlinks.json` (with the app's SHA-256 signing fingerprint) on
   the domain so Android verifies the App Link.

Custom scheme links (`productive://reset-password?oobCode=XXXXX`) are also
supported by `DeepLinkHandler` for testing.

## 4. Receiving the link at runtime

A platform link plugin (e.g. `app_links` / `uni_links`) is required to receive
initial (cold start) and streamed (warm start) links from the OS. When added,
forward received URLs to the already-wired handler:

```dart
appDeepLinkHandler?.handleUrl(url);
```

No such plugin is added here to avoid a new dependency; the handler is the
routing target once one is wired in.

## 5. Testing

1. Trigger a reset email from the login screen's "Forgot Password?" dialog.
2. Open the email on the device and tap the link.
3. The app should open to `ResetPasswordScreen`, show the associated email,
   accept a new password (≥ 6 chars, confirmed), and return to login on success.
