# lamcode – storybook meadow UI

All app logic (auth, progress unlocking, quizzes, analytics, code runner) is unchanged.
This pass only changes how screens look and how you move between them.

## Design kit
- `lib/theme/app_theme.dart` – palette (`LamColors`), text helpers (`LamText`) and the app `ThemeData`
  (yellow pill buttons, cream cards, outlined inputs, dialogs, snackbars).
- `lib/widgets/meadow.dart` – shared building blocks:
  `MeadowBackground` (sky, clouds, hills, trees, flowers), `MeadowScaffold` + `LamTopBar`
  (round back button on every page), `LamPill`, `LamCard`, `LamChip`, `LamTag`, `LamTip`,
  `LamBubble`, `LamNode`, `LamProgressBar`, `StatChips`, `Chalkboard`, `TopicBuildingView`,
  hub icon art and the "me" avatar.
- `lib/widgets/mr_lam.dart` – Mr. Lam is now a marionette: drawn in code, hanging on strings
  from the top of the screen, dropped in with a springy bounce, gently swaying while he talks,
  and pulled back up when he leaves (or when tapped). Same `MrLam('event')` / `MrLam.pending()` API.
- Fonts are bundled in `assets/fonts` (League Spartan, Nunito, JetBrains Mono – SIL OFL).

## New screens (UI only, built from data the app already has)
- `career_screen.dart` – roadmap; interview/resume buttons show "coming soon".
- `profile_screen.dart` – the "me" page with stats and log out.
- `streak_screen.dart` – streak, XP level and badges.
- `utils/rewards.dart` – display-only XP/level/badges computed from the answer log and Progress flags.

## Back navigation
Every page has a back button in its top bar. Pages that are the root of the navigation stack
(e.g. the classroom after it replaces the hub) go back to the hub instead of doing nothing;
the hub's back asks before logging out. The Code Lab editor's back (and the system back)
returns to the experiment list.

## No longer used
`lib/assets/*.png` backgrounds and the old `sidebar`, `home_dashboard`, `level_node`,
`lesson_node`, `continue_learning_card`, `lam_background` widgets are no longer referenced.

---

# Round 2: Ask Mr. Lam, the always-there puppet, and the teacher room

## Mr. Lam the puppet (`lib/widgets/lam_puppet.dart`)
- Hangs on **one string** over every page once a student logs in (added through
  `MaterialApp.builder`, so no screen needs to include him).
- He is lowered in once and **never goes back up**. His speech bubbles fade, but he stays.
- **Tap him** and he is thrown down his string, then the chat slides up with him
  hanging in its header. Close the chat and he is back where he was.
- Drag him sideways if he covers something.
- `MrLam('event')` still works in screens. It now just makes the puppet say the line.

## Ask Mr. Lam: AI chat
- App: `lib/screens/lam_chat_screen.dart`, `lib/services/lam_chat_service.dart`.
- Server: `compiler_backend/chat.js` → `POST /api/lam/chat` (logged-in students only).
- Uses Google Gemini (`gemini-3.1-flash-lite` by default, set `GEMINI_MODEL` to change) through
  the Gemini API. **The API key stays on the server** (`GEMINI_API_KEY` in
  `compiler_backend/.env`). Without a key, Mr. Lam replies that his chalk ran out.
- **No spoon-feeding:** the system prompt forbids complete programs or solutions. Every
  reply is also checked on the server: anything with a code block longer than 4 lines
  (or a full program) is sent back for a rewrite, and trimmed if it is still too long.
- Students are told in the chat that their teacher can see the questions they ask.

## Teacher room (`lib/screens/teacher/`)
- Sign up → "i'm a teacher" → enter the **teacher code** (`TEACHER_CODE` in
  `compiler_backend/.env`; the default is `lamcode-teacher`, so change it). Teachers land on the
  dashboard instead of the student hub.
- **Class tab:** students, active today/week, class accuracy, average app time, quiz answers,
  plus "what to do in class" insights, topics to **repeat in class**, students who need help or
  are inactive, who is excelling, and class app time over 14 days.
- **Topics tab:** class accuracy per topic, the verdict (repeat / quick revision / strong), how
  many students tried it and finished Learn, and who is struggling.
- **Students tab:** every student, with search, status filter and sorting. Each row shows
  accuracy, app time this week, last seen, and strongest/weakest topic. Tap for the full report:
  app time today/week/total, sessions, average session, active days, per-topic accuracy
  (all time and last 7 days), all 18 learn/animate/master floors, daily app time, time per screen,
  lab runs and questions asked to Mr. Lam.
- **Activity tab:** where class time goes, Code Lab compile success per experiment, what they ask
  Mr. Lam about, and the latest questions.

## What the app now sends to the server (students only)
`lib/services/tracking_service.dart`: every quiz answer (queued offline and de-duplicated),
an app-time heartbeat every 30 s with the current screen and a learn/animate/master snapshot,
and Code Lab runs (the lab now sends the login token and uses `ApiConfig.baseUrl`).
Server side: `compiler_backend/insights.js` (tables are created automatically in the existing
SQLite file).
