<p align="center">
  <img src="assets/branding/feedlens_logo.png" alt="FeedLens Logo" width="88" />
</p>

<h1 align="center">FeedLens</h1>

<p align="center">
  <strong>Local-first RSS reader with focused Indian competitive-exam lenses &amp; a clean Casual News mode.</strong>
</p>

<p align="center">
  Built with Flutter · Offline SQLite + FTS5 · On-Demand Reader Extraction · On-Device Text-to-Speech · Zero Accounts or Cloud Lock-In
</p>

---

## Why FeedLens?

General RSS readers flood your feed with market tickers, celebrity gossip, and unrelated sections, while typical current-affairs apps require accounts, subscriptions, or server-side tracking. **FeedLens** gives you a fast, 100% local-first RSS reader on Android with two clean workspaces:

- **Casual News (`Informed Citizen`)** — High-signal Indian governance, economy, science, and optional sports without clickbait or exam jargon.
- **Exam Focus** — Focused lenses for **UPSC CSE**, **Banking & RBI**, **SSC Exams**, **State PCS**, and **Defence (CDS/NDA)** with topic categorization and cross-exam read-state syncing.

---

## Key Features

### Dual Workspace & Cross-Exam Deduplication
- **Separated Modes:** Choose **Casual News** or **Exam Focus** during onboarding (or switch anytime in **Sources & Preferences**).
- **Cross-Exam Deduplication:** Shared feeds (such as *The Hindu*, *Indian Express Explained*, *PIB*, and *RBI*) are stored once in SQLite. Reading or bookmarking an article in one exam automatically marks it across all overlapping lenses.

### Clean Reading & Triage Workflows
- **Single-Row Home Filtering:** Filter by **`Today`**, calendar **`Date`**, **`Unread`**, **`Topics` dropdown**, **`Sources` dropdown**, and **`Clean Feed`** (filters intraday stock tips, tabloid/astrology pieces, and fantasy sports).
- **Date-Grouped Timeline:** Displays `Today`, `Yesterday`, and earlier dates clearly without leaving you with an empty screen early in the morning.
- **Triage Deck:** Swipe or tap through unread stories with separate **Save**, **Listen**, and **Mark Read** actions.
- **On-Demand Reader Mode:** Fetches full article content only when you open an article or start TTS, with structured rendering for **HTML tables**, blockquotes, and code blocks, customizable typography/themes (**Light / Paper / Dark**, Serif / Sans), and a full-page **In-App WebView** fallback (plus free official alternative lookup when a publisher is paywalled).

### Hands-Free Listening (Focus Mode TTS)
- **Local On-Device Voices:** Uses Android's local Google/system speech synthesis (`flutter_tts`) with region and speaker labels, adjustable playback speed (`0.8x`–`2.0x`), and saved playback resume position.
- **Live Word & Line Tracking:** Smooth scrolling lyrics-style focus view with word-level highlighting, **`Sync to active`** recovery, and clear skipping of non-prose blocks (tables/quotes).

### Offline Full-Text Search & Ask AI Helper
- **Instant SQLite FTS5 Search:** Searches titles, summaries, extracted article body text, and authors offline, with reactive bookmark/read state updates and **Recent Searches** history (saved automatically when opening search results).
- **Zero-Cost Ask AI Launcher:** Packages only clean context (article title, source, date, link, and active lens/exam) to launch prompts directly into **ChatGPT**, **Perplexity**, or clipboard (**Gemini / Any AI**) using presets like *Explain Concept & Background*, *Historical Timeline*, or *10-Question Practice Quiz*.

### Local Backup, OPML & Background Sync
- **Single-File Full Backup (`.json.gz`):** Export and restore all downloaded articles, extracted content, read/bookmark status, search history, custom sources, and app preferences via Android's native file picker (supporting **Merge** or **Replace All**).
- **OPML Import / Export:** Import or export standard RSS subscription lists via file picker or clipboard.
- **Background Refresh & Alerts:** Periodic WorkManager updates (~3 hrs) notify you of newly synced articles.

---

## Tech Stack

| Layer | Libraries & Architecture |
| :--- | :--- |
| **Framework** | Flutter (Material UI 3), `flutter_bloc` (BLoC / Cubit), `go_router` |
| **Database & Search** | `drift` + `sqlite3_flutter_libs` with **FTS5** full-text search |
| **Networking & Parsing** | `dio`, `xml` (RSS/Atom + OPML), `html` + custom readability extractor |
| **Reader & Media** | `flutter_widget_from_html_core`, `webview_flutter`, `flutter_tts` |
| **Background & Alerts** | `workmanager`, `flutter_local_notifications` |
| **Android Platform Channels** | Native Kotlin (`MainActivity.kt`) for SAF backup file I/O (`ACTION_CREATE_DOCUMENT` / `ACTION_OPEN_DOCUMENT`) & Play Store app-launch checks |

---

## Project Structure

```text
lib/
├── app/
│   ├── bloc/           # AppCubit (mode/lenses, dark mode, preferences, backup reload)
│   ├── router/         # GoRouter routes + predictive back dispatcher for TTS overlay
│   └── theme/          # Material 3 theming & lens accent colors
├── core/
│   ├── db/             # Drift schema, migrations, cross-exam queries, FTS5, backup snapshot
│   ├── intelligence/   # Topic tagger, URL canonicalizer & noise pattern filter
│   ├── models/         # Feed, exam, source, TTS & stats models
│   ├── network/        # Dio client, RSS/Atom parser & on-demand Readability extractor
│   ├── opml/           # OPML XML parser & exporter
│   ├── repositories/   # FeedRepository (sync, extraction, cross-exam CRUD)
│   └── services/       # BackupService (.json.gz), AskAiService, SettingsService, BackgroundSyncService
└── features/
    ├── bookmarks/      # Saved articles view & Cubit
    ├── feed/           # Home feed, date grouping, dropdown filter bar, triage deck
    ├── onboarding/     # Two-path onboarding (Exam Focus vs Casual News)
    ├── reader/         # Distraction-free reader, HTML tables, Ask AI sheet, WebView
    ├── search/         # Offline FTS5 search + Recent Searches history
    ├── sources/        # Mode switch, Preferences, Full Backup/OPML UI & RSS manager
    └── tts/            # TtsCubit, voice picker, mini-player & Focus Overlay
```

---

## Getting Started

### Prerequisites
- Flutter SDK (Dart `^3.14.0`)
- Android SDK (for building/running Android APKs; `compileSdk = 37`)

### Install & Run
```bash
# Install Dart/Flutter dependencies
flutter pub get

# Generate Drift database code (needed only if modifying tables)
dart run build_runner build --delete-conflicting-outputs

# Run static analysis and tests
flutter analyze
flutter test

# Build arm64 Android release APK
flutter build apk --release --target-platform android-arm64
```

---

## Open Source & Contributions

- All curated starter RSS feeds are listed in [`assets/starter_packs/default_exam_feeds.json`](assets/starter_packs/default_exam_feeds.json) — PRs adding reliable public RSS feeds or improving extraction/table formatting are welcome!
- Note: Before publishing signed Play Store releases, configure your own Android release keystore in `android/app/build.gradle.kts` (debug signing is enabled by default for local release builds).

---

## Legal & Content Notice

FeedLens is an **RSS feed reader & client**. Articles, headlines, and linked content belong to their respective publishers and official government portals. Feeds are fetched directly from public RSS/Atom URLs onto the user's device, with no central server scraping, hosting, or redistributing publisher content.

**Developer Contact:** [dheerajreddy.tech@gmail.com](mailto:dheerajreddy.tech@gmail.com) · [GitHub Issues](https://github.com/Dheeraj-Reddy-Mallapu/feed_lens/issues)
