# Alpha GO 1.6.1: device test build

State of this branch on 2026-12-28. It has not been released. Use it to see where the app stands on a real phone.

## Install on an Android phone from a fresh checkout

1. `git fetch origin && git checkout release-1.6.1`
2. Copy `.env.example` to `.env`. Set `MAPBOX_TOKEN` to a public Mapbox token (`pk.…`); the map is blank without it. Leave `API_BASE` as it is to talk to the live backend.
3. `flutter pub get` (Flutter 3.44 or newer, Android SDK 34).
4. On the phone: Settings > About phone > Software information, tap Build number seven times, then turn on USB debugging in Developer options. Plug it in and accept the prompt.
5. `flutter devices` should list the phone. Then `flutter run --release`, or build and install:
   `flutter build apk --release --split-per-abi --target-platform android-arm64` and
   `adb install -r build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`

Without the release keystore the build is signed with that machine's debug key. That is fine for testing. A phone that already has a store-signed or release-signed Alpha GO must have it uninstalled first, because Android refuses an update signed with a different key.

Before trusting a build, run `scripts/release_check.sh <apk>`. It fails if the Bitcoin library is missing from the APK, which is what broke 1.5.0 and 1.6.0.

## What this build is

- Version 1.6.1+4. Tabs: Events, Chats, Map, Topsi, Profile.
- Accounts, profiles, chats and VIBE balances come from the backend at `go.alphaprotocol.network`. A test on this build creates real accounts there.
- The Bitcoin wallet is hidden. Build with `--dart-define=BITCOIN_WALLET=on` to show it.
- Recovery phrase backup quiz, screenshots blocked on sensitive screens, withdraw review step, update banner.

## Known gaps to look at on the device

- The event guide is still fixed to TOKEN2049 Singapore (October 2026): `lib/models/sgt.dart`, `lib/services/api.dart`, the share text in `profile_screen.dart`. The web app has moved on to newer guides; the phone app has not.
- VIBE withdrawals call a testnet contract address that no longer holds the token. Expect a withdrawal to fail.
- Topsi replies need the backend's AI key to have credit. Without it the app shows "temporarily unavailable".
- `flutter analyze` reports 26 notes, none of them errors.
- No iOS build has been tried on this branch.

## What to check

1. Sign up, save the profile, close and reopen the app: it should stay signed in.
2. Map: pins draw, and the time dial changes which are shown.
3. Events: search, open one, save it.
4. Chats: open the Topsi chat and send a message.
5. Profile: VIBE balance shows; try the withdraw dialog and note what it says.
6. Lock the phone and return: the lock screen should come back.
