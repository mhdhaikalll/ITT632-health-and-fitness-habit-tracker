# VitalHabit

A habit-first health and fitness tracker (ITT632 group assignment). Log water,
meals, workouts, sleep and weight; get a daily 0–100 health score, a
weather-aware water goal and weekly insights.

General wellness guidance only. Not medical advice.

## What it does

- **Today:** your day as a short route with four stops: Hydrate (water),
  Fuel (meals, calories, macros), Move (workouts) and Rest (sleep). Each stop
  turns solid with a tick once you reach it. A status line shows today's score
  and opens its breakdown; a streak chip counts consecutive logging days.
- **Log:** add water, meals, workouts, sleep and weight. Meal search covers
  Open Food Facts (submit-only, cached) with a bundled list of Malaysian dishes
  shown first, plus manual entry. Entries can be edited, deleted and undone.
- **Weekly:** average score, days logged, a daily-score chart, plain-language
  insights and goal suggestions.
- **Profile:** edit details, city, reminder time and time zone. Targets are
  recalculated by the server.
- **Onboarding:** three short steps, then a summary of your daily targets.
- **Reminders:** a daily push reminder, sent only between 07:00 and 22:30.

Every screen is described, with screenshots, in
[`screenshots/README.md`](screenshots/README.md).

## Design

The look is called **The Day Line**: a transit-line diagram of your day, in
four line colours (water blue, food orange, move green, rest violet). It has a
light and a dark theme, uses the Atkinson Hyperlegible Next typeface (bundled
under the SIL Open Font License), keeps 48 dp tap targets and works at 1.5×
text size.

| Part | Where | Stack |
| --- | --- | --- |
| R1 Mobile app | `lib/` | Flutter, Riverpod, go_router, Firebase SDKs |
| R3 In-house API | `api/` | Node, Express 5, TypeScript, firebase-admin |
| P1 Firebase | `firebase/` | Auth, Firestore (rules + indexes), Cloud Messaging |
| P2 Open Food Facts | called from the app | Food search (submit-only, cached) |
| P3 OpenWeather | called from the API only | Weather tip and water bonus |

Design decisions are logged in [`docs/DECISIONS.md`](docs/DECISIONS.md).

## Secrets

Nothing secret is committed. Each person supplies their own:

| File / value | Used by | Template |
| --- | --- | --- |
| `android/app/google-services.json` | App (Android) | `google-services.json.example` |
| `ios/Runner/GoogleService-Info.plist` | App (iOS) | — (`flutterfire configure`) |
| `api/.env` (service account, OpenWeather key, `CRON_SECRET`) | API | `api/.env.example` |

Use a **dev** Firebase project only. Without the Firebase files the app opens a
"Firebase is not configured" screen instead of crashing.

## Run the API

```sh
cd api
npm ci
cp .env.example .env   # fill in the values
npm run dev            # http://localhost:8080/health
```

Checks: `npm run typecheck && npm run lint && npm run format:check && npm test`.
Contract: `api/openapi.yaml`; manual tests: `api/postman/`.

Firestore rules tests need the emulator (Firebase CLI + **Java 21**):

```sh
firebase emulators:exec --only firestore --project demo-vitalhabit \
  --config firebase/firebase.json "cd api && npm run test:rules"
```

### Reminder job demo

The daily reminder runs when something calls the job endpoint (for example a
free cron service every 15 minutes):

```sh
curl -X POST "$API_BASE_URL/api/jobs/daily-reminder" \
  -H "x-cron-secret: $CRON_SECRET"
```

## Run the app

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run \
  --dart-define=API_BASE_URL=http://10.0.2.2:8080 \
  --dart-define=OFF_CONTACT=your-team-contact@example.org
```

- `API_BASE_URL` — the API (`10.0.2.2` is the host machine from the Android
  emulator).
- `OFF_CONTACT` — the contact put in the Open Food Facts `User-Agent`, as their
  etiquette asks. Never hard-code a personal email.

Checks: `flutter analyze && flutter test`.

**Cold start:** a free-tier API host may sleep. The first request can take up to
30 seconds; the app waits longer on the first call and shows a "server is
waking up" message if it still times out.

## Data sources

- Food data from Open Food Facts contributors, under the Open Database License.
- Weather data by OpenWeather.
- Malaysian dishes: approximate values based on MyFCD (see D19).
- Typeface: Atkinson Hyperlegible Next, SIL Open Font License
  (`assets/fonts/OFL.txt`).
