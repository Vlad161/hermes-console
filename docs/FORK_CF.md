# Hermes Console CF (private fork)

This fork adds two things to upstream `xP3ta/hermes-console`:

1. **Per-connection extra HTTP headers**, with a **Cloudflare Access preset**
   (`CF-Access-Client-Id` / `CF-Access-Client-Secret`) and a free-form
   **Custom** preset (any RFC 7230 header name/value pair; app-managed headers
   such as `Host`, `Cookie`, `Authorization` are rejected).
2. A **`cf` product flavor** so the build installs side by side with the
   original Console, plus a GitHub Actions workflow that signs and publishes
   the APK.

## Where the setting lives

Onboarding / connection screen → **Connect manually** → sign-in method
**Browser** → **Extra headers**. The values are stored per connection in the
Android Keystore (`SecureStorage`, key `headers_json_<connectionId>`) and are
injected only into requests and WebSockets addressed to that connection's
Dashboard origin. The browser sign-in itself uses the user's own Cloudflare
Access identity; the service token authenticates the app's API traffic after
sign-in.

## Build

The `cf` flavor uses `applicationId = dev.xpetalab.hermesconsole.cf` and the
launcher label **Hermes Console CF**. Release builds require a keystore:

```properties
# key.properties at the repository root
storeFile=hermes_console_cf.jks   # relative to android/app
storePassword=...
keyAlias=hermes-console-cf
keyPassword=...
```

CI (`.github/workflows/build-cf.yml`) reads the keystore from the
`CF_KEYSTORE_BASE64` / `CF_KEYSTORE_PASSWORD` / `CF_KEY_ALIAS` /
`CF_KEY_PASSWORD` repository secrets and publishes `cf-v*` tag builds as
GitHub Releases (APK + `SHA256SUMS.txt`).
