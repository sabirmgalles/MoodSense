# MoodSense AI

Intelligent emotion detection, music recommendation, and mental wellness
assistant. React Native frontend, Flask backend.

```
moodsense-ai/
├── backend/          Flask API (auth, emotion detection, chat, voice, music,
│                      journal, analytics, notifications, profile)
└── mobile/            React Native app (17 screens, Redux Toolkit, two-theme
                       design system: Pure White / Pure Black)
```

## Backend setup

```bash
cd backend
python -m venv venv
source venv/bin/activate        # Windows: venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env            # then fill in real secrets/API keys
flask db init && flask db migrate -m "init" && flask db upgrade
python run.py
```

The API serves at `http://localhost:5000/api`. Health check: `GET /api/health`.

**Heavy ML dependencies** (`deepface`, `mediapipe`, `tensorflow`, `whisper`)
download pretrained weights on first use — the first request to
`/api/emotion/detect` or `/api/voice/transcribe` will be slow while models
download and cache locally.

## Mobile setup

```bash
cd mobile
npm install
npx pod-install ios    # iOS only
npm run android        # or: npm run ios
```

Update `src/services/api.ts`'s `BASE_URL` to point at your backend:
- Android emulator: `http://10.0.2.2:5000/api` (already set)
- iOS simulator: `http://localhost:5000/api`
- Physical device: your machine's LAN IP, e.g. `http://192.168.1.x:5000/api`

## What's scaffolded vs. what's stubbed

**Fully wired:** auth (register/login/JWT refresh), emotion detection route +
service (MediaPipe face + DeepFace emotion classification, remapped to this
app's 8-label set), mood journal CRUD, analytics summary + wellness score,
chat session/history persistence, theming system (Redux-driven, applied
throughout navigation + all screens), app-wide i18n in English/French/Arabic/
Tunisian dialect (see below), Redux store with 6 slices.

**Stubbed with clear `TODO`s** (wire up real credentials/logic when ready):
- Spotify / YouTube Music track fetching (`music_recommender.py`)
- LLM chat replies (`chat_assistant.py` — currently returns a placeholder
  unless `LLM_API_KEY` is set)
- Google / Apple OAuth login (`auth.py`)
- Camera frame → base64 encoding in `LiveCameraScreen.tsx` (needs
  `react-native-fs` or a frame processor for continuous streaming)
- Audio recording in `VoiceConversationScreen.tsx` (needs a native audio
  recorder library)
- Push notifications are currently pull-based (`GET /api/notifications/`) —
  swap in FCM/APNs for real push delivery

## App-wide languages (i18n)

The whole UI (not just the AI chat) now supports **English, French, Arabic,
and Tunisian dialect**, via `i18next` + `react-i18next`:

- Translation files: `mobile/src/i18n/locales/{en,fr,ar,tn}.json`
- Config: `mobile/src/i18n/index.ts`
- `mobile/src/i18n/LanguageContext.tsx` keeps the selected language in Redux
  (`languageSlice`), calls `i18n.changeLanguage`, and flips RTL layout for
  Arabic via `I18nManager`.
- Users can pick a language from the Welcome screen (before logging in) or
  from Settings/Profile (after logging in) — screen: `LanguageSelectionScreen`.
- All 17 screens now read their strings via `useTranslation()`'s `t()`
  instead of hardcoded English text.

Run `npm install` in `mobile/` to pull in the two new dependencies
(`i18next`, `react-i18next`) before building.

To add a 5th language: add `locales/<code>.json` with the same keys, add
`<code>` to `SUPPORTED_LANGUAGES` in `src/i18n/index.ts`, and register the
resource in the same file's `i18n.init({ resources: ... })` call.

## Windows app (double-click, own window, own icon)

*Created by Sabir MGALLES*

1. Install **Python 3.12** from python.org (tick "Add python.exe to PATH") - once.
2. Double-click **`MoodSense.vbs`**. The first time it installs everything by itself
   (a few minutes, internet needed), then opens MoodSense AI in its own window.
3. Double-click **`CREATE_DESKTOP_SHORTCUT.vbs`** once to get a *MoodSense AI* icon on the Desktop.
   From then on: click the icon -> the app opens, no terminal. Closing the window stops the server
   (**`STOP_SERVER.vbs`** also stops it).

How it works: one local server (`backend/`) serves both the API and the web UI (`backend/web`),
and the window is Edge/Chrome in "app" mode. Everything stays on your PC (127.0.0.1).
The webcam is used for the mood scan; allow the camera the first time.

Rebuild the UI after changing the code (developers only): `cd mobile && npx expo export --platform web`,
then copy `mobile/dist` to `backend/web`.

## Android phone (optional)

The same code also builds an Android APK through GitHub Actions (`.github/workflows/build-apk.yml`):
Actions > Build Android APK > Run workflow, then download the APK. Set **MOODSENSE_HOST=0.0.0.0**
on the PC and enter `http://PC-IP:5000` in the app (Login > Server address). Note: the phone camera
screen still needs its frame-encoding step finished; the Windows camera screen is complete.

## Design system

Only two themes exist by design — see `mobile/src/theme/colors.ts`. Do not
add additional color palettes; all screens should stay black/white + one
blue accent.

## A note on the wellness features

`services/wellness.py` includes a `should_nudge_toward_support` check that
looks for a persistent run of low-mood entries and gently suggests the user
talk to someone they trust or a professional — this is a supportive nudge,
not a diagnosis, and the app should never claim to replace professional
mental health care (see the Help & About screen copy).
