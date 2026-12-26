# Flash Trainer

Flutter app for Flash Trainer light pods: connects to the pods over Bluetooth LE, runs
training sessions and keeps training history. Accounts and profiles come from the
[Flash Trainer backend](https://github.com/AndrewEmad14/flash-trainer-backend).

## Running the app

```bash
flutter pub get
flutter run
```

### Choosing the backend

The app reads the backend address from `API_BASE_URL` when it is run or built. Nothing in
the code needs to change to switch servers.

| Backend | Command |
|---|---|
| Local backend, Android emulator (default) | `flutter run` |
| Cloud dev server | `flutter run --dart-define-from-file=config/dev.json` |
| Any other address | `flutter run --dart-define=API_BASE_URL=http://192.168.1.20:3000/` |

**First-time setup for the cloud dev server:** copy the template and put the server URL in it.

```bash
cp config/dev.example.json config/dev.json
```

```json
{
  "API_BASE_URL": "https://your-dev-server.example.com/"
}
```

`config/dev.json` is gitignored, so each developer keeps their own copy. The URL is not a
secret (anyone can read it from the installed app); it's kept out of git so switching
servers is a command-line choice, not a code change.

**Local backend notes**

- Start the backend first (see its README): Postgres via `docker compose up -d`, then the
  server on port `3000`.
- `10.0.2.2` means "the computer running the emulator", so the default only works on the
  **Android emulator**.
- On a **real phone**, use your computer's Wi-Fi IP, with the phone on the same network:
  `flutter run --dart-define=API_BASE_URL=http://<your-LAN-IP>:3000/`
- Plain `http://` is allowed in **debug builds only**
  (`android/app/src/debug/AndroidManifest.xml`). Release builds need an `https://` backend.

### Debug logs

In debug builds, every request is logged to the `flutter run` terminal (or the IDE's Debug
Console). Passwords, tokens and the `Authorization` header are printed as `***`.

| Prefix | What it shows |
|---|---|
| `[API] -->` | Request: method, full URL, body |
| `[API] <--` | Response: status code, body |
| `[API] <-- ERROR` | Failure: error type (e.g. `connectionError`, `connectionTimeout`), cause, server reply |
| `[AUTH]` | A failed sign-in, registration or password reset, with a stack trace |
| `[LINK]` | An email link arrived (`received verify-email` / `received reset-password`) or was ignored. The link and its token are never printed |

The full URL in the `[API] -->` line shows which backend the app is actually calling.

## Testing email links

The backend emails two kinds of link: verify email and reset password. The email opens a
web page on the backend (`APP_LINK_BASE_URL`), which forwards to the app with
`flashtrainer://verify-email?token=…` or `flashtrainer://reset-password?token=…`.

You can open these links without an email. A made-up token opens the right screen, and the
backend then answers "link not valid", which is enough to check the screens:

```bash
# Android (emulator or USB device)
adb shell am start -a android.intent.action.VIEW \
  -d "flashtrainer://reset-password?token=test"

# iOS simulator
xcrun simctl openurl booted "flashtrainer://verify-email?token=test"
```

Try both while the app is open and after closing it fully (cold start):

```bash
adb shell am force-stop com.example.flash_trainer_app_bloc
xcrun simctl terminate booted com.example.flashTrainerAppBloc
```

To test the full flow, request a real link (register, or **Forgot Password?** on Sign In),
then open the email on the phone. On an emulator, copy the `flashtrainer://` link from
the backend's landing page into the `adb` command. A local backend with the `console`
mail adapter and `NODE_ENV=development` prints the whole email, links included, to its log.
Reset links last 1 hour and work once; verification links last 24 hours. A newer request
replaces the older link.

## Before opening a PR

CI runs these on every PR into `main` and `release/**`. Run them locally first:

```bash
dart format lib test                 # CI fails if anything is unformatted
flutter analyze --no-fatal-infos     # no errors or warnings allowed
flutter test
flutter build apk --debug            # must print no "Warning" lines
```

## Requirements (Android build)

| Tool | Version |
|---|---|
| Flutter | 3.47.x (CI uses 3.47.9) |
| JDK | 17 or newer (Temurin 21 and Android Studio's bundled Java 25 both work) |
| Android SDK Platform | 37 (`sdkmanager "platforms;android-37.0"`) |
| Android Studio | a version that supports AGP 9.5 (only needed to open `android/`) |

The project uses Gradle 9.6.0, Android Gradle Plugin 9.5.2 and Kotlin 2.3.21
with AGP's built-in Kotlin. The wrapper downloads Gradle itself.

After pulling the toolchain upgrade for the first time, run:

```bash
(cd android && ./gradlew --stop)   # stop old Gradle 8 daemons
flutter clean && flutter pub get
flutter build apk --debug
```

If you created an `android-37 -> android-37.0` symlink in your SDK
`platforms/` folder as a workaround, it's no longer needed:
`rm ~/Library/Android/sdk/platforms/android-37`.
