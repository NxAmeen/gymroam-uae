# Free setup: what you do by hand

The whole project runs on free services. Nothing here needs a credit card.
Items marked **(store)** cost money and are not needed for development, testing on your own phones, or
sharing APK files with testers.

## 1. Tools on your PC (free)

1. **Git**: already installed.
2. **Flutter 3.50.1**: already at `C:\Users\ameen\dev\flutter`.
3. **Android Studio** (https://developer.android.com/studio). In its setup wizard, accept the licences. Then
   run `flutter doctor --android-licenses` in PowerShell and answer **y** to each.
4. **Docker Desktop** (https://www.docker.com/products/docker-desktop), personal use is free. Needed to run
   Supabase locally. Start it once and leave it running while you develop.
5. **Node.js 24** (https://nodejs.org) if not already installed.

## 2. GitHub (free)

1. Create a **private** repository named `gymroam-uae` at github.com/new. Do not tick any extra files.
2. Tell me the address and I will push the branches.

## 3. Supabase (free plan, no card)

1. Sign up at supabase.com and create a project. Choose the region closest to the UAE that the list offers.
2. Note the project URL and the **publishable** key (Settings → API). Never copy the service role key into a
   Flutter file.
3. Locally, from the project folder:
   ```powershell
   npx supabase start
   npx supabase db reset
   ```
   This runs everything on your PC for free.
4. For the hosted project later: `npx supabase link --project-ref <ref>` then `npx supabase db push`.

Free-plan limits to know: the project **pauses after a week without activity**, backups are not kept daily,
and there is a monthly bandwidth cap. These are fine for testing.

## 4. Firebase (free Spark plan, no card)

1. Go to console.firebase.google.com and create a project named `gymroam-uae`. Turn Google Analytics **off**.
2. Add an **Android** app with package name `ae.gymroam.member_app`. Download `google-services.json`
   and keep it locally. It is not needed by the code, but Firebase asks for it.
3. Find the values the app needs (Project settings → General, and the app's config):
   `FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_SENDER_ID`, `FIREBASE_PROJECT_ID`.
4. Project settings → **Service accounts** → **Generate new private key**. This is a secret. Save the file
   outside the project, and store the whole JSON on one line as the `FCM_SERVICE_ACCOUNT_JSON` secret
   (`npx supabase secrets set FCM_SERVICE_ACCOUNT_JSON="..."`). Never commit it.
5. Run the app with the Firebase values and `FIREBASE_ENABLED=true`:
   ```powershell
   flutter run --dart-define-from-file=..\..\.env --dart-define=FIREBASE_ENABLED=true --dart-define=FIREBASE_API_KEY=... --dart-define=FIREBASE_APP_ID=... --dart-define=FIREBASE_SENDER_ID=... --dart-define=FIREBASE_PROJECT_ID=...
   ```
6. Check on a phone that a registration token appears in the `devices` table, then run the
   `send_notifications` function with `x-cron-secret` to deliver a test message.

iPhone push needs an Apple developer account (**store**) and is not set up.

## 5. Map (free, no key)

The map uses OpenStreetMap. Nothing to create. Its attribution line is shown on the map as required.

## 6. Local phone sign-in (free)

Phone sign-in needs an SMS provider, which costs money. For development, use the test number
**+971500000001** with code **123456** (set in `supabase/config.jsonc`). For real members, phone sign-in
waits for an SMS provider. Email sign-in works without one.

## 7. Email (free)

Supabase's built-in email is for development only and sends very few messages per hour, which is set in
`supabase/config.jsonc`. Receipts and sign-in emails for real members need an email provider, which has a
free tier, when you are ready.

## 8. Web portal hosting (free)

Firebase Hosting, free on the Spark plan:

```powershell
npm install -g firebase-tools
firebase login
cd apps\web_portal
flutter build web --dart-define-from-file=..\..\.env
firebase init hosting   # public folder: build/web, single-page app: yes
firebase deploy --only hosting
```

## 9. Android test builds (free)

Build an APK and send it to testers yourself, without the Play Store:

```powershell
cd apps\member_app
flutter build apk --dart-define-from-file=..\..\.env
```

The file is at `build\app\outputs\flutter-apk\app-release.apk`. It is signed with the debug key for now.
Testers must allow installs from unknown sources. Do not publish it as a store release.

## 10. Things that are **(store)**, not free

- **Apple Developer Program** (about US$99 a year): needed for iPhone builds on real phones, TestFlight and the
  App Store. A Mac is also needed for iOS builds.
- **Google Play Console** (about US$25 once): needed to publish on Google Play.
- **Payment gateway**: later, as agreed.
- **Lawyer** for the terms, privacy, waiver and refund texts: needed before public launch.

## 11. Decisions still open

- App IDs: `ae.gymroam.member_app` (current) or `ae.gymroam.member` (in the plan). They cannot change after
  publishing.
- Scanner app ID: `ae.gymroam.gym_scanner` (current) or `ae.gymroam.scanner`.
- Push text is currently bilingual. It may need to follow each member's language.
