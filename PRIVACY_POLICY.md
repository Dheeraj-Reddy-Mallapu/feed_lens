# Privacy Policy for FeedLens

**Effective Date:** December 8, 2026  
**Developer:** Dheeraj Reddy Mallapu  
**Application ID:** `com.dheeru.feedlens`  
**Source Repository:** https://github.com/Dheeraj-Reddy-Mallapu/feed_lens

FeedLens is a **local-first RSS feed reader** designed with strict privacy by default. We do not operate any backend servers, user accounts, advertising networks, analytics trackers, or crash-reporting SDKs.

---

## 1. Data Stored on Your Device
All app data is stored strictly locally on your device inside SQLite and `SharedPreferences`:
- RSS feed subscriptions (curated and user-added URLs)
- Downloaded article headlines, summaries, and on-demand extracted reading text
- Read/unread status, bookmarks, text-to-speech playback position, and recent search queries
- App preferences (selected mode/exam lenses, theme, preferred TTS voice, and AI assistant choice)

**We never collect, transmit, or have access to any of this data.**

---

## 2. Network Requests & Third-Party Content
FeedLens connects directly from your device to:
1. **Public RSS/Atom Feeds & Article Web Pages:** When refreshing feeds or opening articles in Reader Mode / WebView, your device fetches public content directly from the respective publishers and government portals (such as *The Hindu*, *Indian Express*, *PIB*, *RBI*, *Livemint*, etc.). Those publishers' standard server logs and privacy policies apply to direct requests.
2. **External AI Assistants (User-Initiated Only):** When you explicitly tap **Ask AI**, FeedLens builds a prompt containing only the article title, source, date, link, and active lens, and opens ChatGPT, Perplexity, or your clipboard on your device. Nothing is sent automatically or without your tap.
3. **On-Device Text-to-Speech:** Speech synthesis uses the system TTS engine installed on your Android device (such as Google Speech Services or open-source TTS engines).

---

## 3. Permissions Used
- **`INTERNET`:** Required to fetch RSS/Atom feeds and load articles on demand.
- **`POST_NOTIFICATIONS` (Optional):** Used only to notify you on-device when background feed refreshes fetch new articles.
- **Storage Access Framework (`ACTION_CREATE_DOCUMENT` / `ACTION_OPEN_DOCUMENT`):** Used only when you choose to export or restore a local `.json.gz` backup or `.opml` file.

---

## 4. News & Publisher Attribution Notice
FeedLens is an independent RSS feed reader and is **not affiliated with any government agency, UPSC, RBI, SSC, or media publisher**. All news headlines, summaries, and linked articles remain the intellectual property of their respective publishers and official portals.

---

## 5. Contact & Data Deletion
You can delete all locally stored data at any time by clearing app storage or uninstalling FeedLens. For questions, feedback, or publisher inquiries, please contact:
- **Email:** [dheerajreddy.tech@gmail.com](mailto:dheerajreddy.tech@gmail.com)
- **GitHub Issues:** https://github.com/Dheeraj-Reddy-Mallapu/feed_lens/issues
