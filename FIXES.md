# Round 2 – fix pass

## Build / setup
- `lib/widgets/stat_card.dart` was a stray copy of an old `main.dart` (imported a file that
  doesn't exist, so `flutter analyze` failed). It is a real `StatCard` widget again.
- `test/widget_test.dart` was the default counter test and always failed. It now checks the app
  opens on the login screen.
- Removed the unused `firebase_core`, `firebase_auth` and `cloud_firestore` packages (no code
  used them; they slow builds and break Windows/Android builds without Firebase setup).
  `pubspec.lock` was deleted – `flutter pub get` recreates it.
- Android: added the `INTERNET` permission and allowed plain `http://` (the backend has no
  HTTPS), so release builds and real phones can reach the server.
- macOS: added the outgoing-network entitlement. iOS: allowed local-network `http://`.
- Backend: `npm start` hides the harmless SQLite "experimental" warning; needs Node 22.13+.

## Navigation
- Finishing a learn/animate/master floor used to push a **new** copy of the topic building on
  top of the old one, so back went to a stale building. For arrays, finishing master cleared the
  whole stack and left the building with **no way back**. Floors now return to the building you
  came from (`lib/utils/nav.dart`), which refreshes to show the new unlocks.

## Progress
- Linked Lists master was never marked complete, so the classroom stayed stuck on it.
  Stack / queue / linked-list master now count as soon as the quiz ends (not only after
  pressing continue).
- Progress, XP/answer log and streak were in memory only and shared between accounts on the
  same device. They are now saved **per student** and restored on login – also from the server
  (`GET /api/track/me`), so a new phone gets progress back. The server never un-finishes a floor.
- The streak was hard-coded dummy data (everyone had 5 days). It now counts the days the
  student actually used the app.

## Round 2 – fix 3
- **Ask Mr. Lam now uses Google Gemini** instead of Anthropic. Put `GEMINI_API_KEY` in
  `compiler_backend/.env` (free key from https://aistudio.google.com/apikey). The default model is
  `gemini-3.1-flash-lite`; if that name is not found the server retries with `gemini-flash-latest`.
  The no-full-code rules and the code check are unchanged.
- **Student activity shows on the teacher dashboard:**
  - every tap/click anywhere in the app and every character typed in the Code Lab and the
    Mr. Lam chat are counted, plus each screen the student opens (with the time);
  - the app reports right after login, every 15 s (was 30 s) and just before logout, so even a
    short visit appears;
  - teacher room: "using the app now", taps and characters typed today, a "live activity" feed
    (activity tab), an online dot and current screen per student, and a per-student activity card;
  - the dashboard and student report refresh themselves every 20 s.
  New database columns/tables are added automatically on server start.
