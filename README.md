# Outpass Signing App

A Flutter app for digital outpass signing with three roles: **Student**, **Parent**, **Warden**.

## What's included

- Login + Register (role selector: student / parent / warden)
- **Student**: fill profile (name, year, hostel, block, room, phone, parent's phone, ID card photo), submit outpass requests (reason, leaving/returning date-time, emergency flag), track status
- **Parent**: automatically sees their child(ren) — matched by phone number — views full details, taps a Permit/Deny action (with a confirm dialog) on pending requests
- **Warden**: dashboard with three tabs — Emergency, Regular, Signed. Emergency requests are surfaced first. A checkbox signs the outpass, which instantly updates the student's status to "Signed"

## How data is stored right now

This build uses a single in-memory `DataStore` (`lib/services/data_store.dart`) so you can run it immediately with **no backend setup**. That means:
- All accounts/requests reset when the app restarts.
- It's meant as a working prototype/demo of the full flow, not production-ready storage.

To make it persistent, the natural next step is to swap `DataStore`'s internals for either:
- **Firebase** (Firebase Auth + Firestore) — cleanest for a student project, has real-time sync so parents/wardens see updates instantly, and free tier is generous.
- Or a REST API + database you host yourself.

The screens all only ever call `DataStore.instance.*`, so this swap wouldn't require rewriting the UI.

## How to run it

1. Install the Flutter SDK if you don't already have it: https://docs.flutter.dev/get-started/install
2. Unzip this project, then from inside the folder run:
   ```
   flutter pub get
   flutter run -d chrome        # run as a web app
   # or
   flutter run                  # run on a connected device/emulator
   ```
3. Demo warden login is pre-seeded: **username `warden`, password `warden123`**.
4. To try the full flow:
   - Register a **Student** account → fill in the profile → note the "Parent's Phone Number" you enter.
   - Register a **Parent** account using that *same* phone number → their child will show up automatically.
   - As the student, submit an outpass request.
   - As the parent, open the child, tap Permit (or Deny).
   - As the warden (or a new Warden account), check the Emergency/Regular tab and tick "Sign Outpass".
   - Log back in as the student — status now shows "Signed".

## Known simplifications (easy to extend)

- Passwords are stored in plain text in memory — fine for a demo, not for production (use Firebase Auth or hashed passwords + a real backend).
- Parent-to-child linking is done purely by matching phone numbers. You could instead generate an invite code per student for more control.
- ID card photo is stored as in-memory bytes (works fine on web and mobile) but isn't uploaded anywhere persistent yet.
- No push notifications — parents/wardens need to open the app to see new requests. Firebase Cloud Messaging would solve this next.
