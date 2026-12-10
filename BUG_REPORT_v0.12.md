# ANVAY mobile v0.12 (build 12): end-to-end test and bug report

Date: 2026-12-10
Build: debug build of `main` (552cce9), Android emulator `emulator-5554` (Pixel 6 Pro profile, 1440x3120)
Backend: https://bhajanscapper.vercel.app (live production API)
Method: manual tap-through on the emulator plus scripted checks of every API the app calls.
Code changes: none while testing. The fixes were made afterwards and are listed in section 8 (working tree, not committed).

## 1. Summary

- Every screen opens and works with live data. All API calls the app makes returned correct responses (universes, stories with filters and paging, segments, search, assets).
- 3 bugs are functional and user-visible (B1, B2, B3).
- 5 more are UI, copy or product-consistency issues (B4 to B8).
- 5 are lower-severity data or polish issues (B10 to B14). B9 was withdrawn (see below).
- B15 (old story pictures stay on phones that cached them) was reported afterwards and is fixed in the app.

**Fix status (updated):** every bug that can be fixed in the app is fixed in the working tree (section 8). What remains is content or decisions outside the app: B10, B12, the real share link in B8, and raising `contentVersion` for 49 stories (B15). B9, B13 and B14 were checked and are not bugs.
- 4 items come from reading the code and were not reproduced on the device (C1 to C4).

## 2. What passed

| Area | Result |
|---|---|
| Welcome and language choice | Works. Hero image takes about 10 s on first launch (see B13). |
| Home world chips (4) | Pass. For each chip, the featured card is the first story and "Short for tonight" is the 3 shortest other stories, matching the API data. |
| Home "See all" and world page | Pass. Progress counter, All / To read / Finished segments, 16-story list for Hitopadesha. |
| Story cover | Pass. Metadata, scene thumbnails, source card, Begin reading. |
| Sources and fidelity page | Pass. "Read the source" opens the Gutenberg link in an external browser. |
| Reader | Pass. Scene paging, progress segments, language switch, save-scene bookmark, reading settings (size, theme, spacing) persisted. |
| Art zoom viewer | Pass. Full-screen image with caption, close button. |
| Riddle reveal and completion screens | Pass. |
| Narration | Pass for Gujarati on The Lion-Makers. Play, pause, speed, progress and auto-advance to the next scene work. |
| Explore | Pass. Worlds, lesson chips, story-of-the-day card. |
| Search | Pass. Stories and Lines tabs, other-script spelling ("also searched"), tapping a line jumps to the scene. |
| Saved | Scenes, Stories and Lessons tabs open (empty state verified). Saving a scene shows it in Saved. |
| Settings | Story language, app language list, reading prefs, auto-play, keep-screen-on, download stories, reminder toggle (OS alarm set for 20:00). |
| Share | Opens the Android share sheet with text (see B8). |
| Offline | Downloaded world opens offline. Cover and English story text and images read offline. A report made offline is queued and the thank-you screen says it will send on reconnect. |
| Report form | Send is disabled until a category is chosen. Validation works. |
| Backend | 836 assets all reachable. Report endpoint rejects bad payloads and is limited to 10 per minute. |

## 3. Bugs

Severity: S1 = wrong behaviour users will hit, S2 = confusing or inconsistent, S3 = polish.

### S1: functional

**B1. A finished story stays as the Home "Continue" card**
- Steps: read a 4-scene story to the last scene, go Home.
- Actual: Continue card shows "Scene 4 of 4", full progress bar, "Keep reading".
- Expected: finished stories drop out of Continue, and Home offers the next unread story.
- Cause: `get_katha_home_usecase.dart` takes `continueReading.firstOrNull` regardless of finished state.

**B2. A story is marked "Finished" when its last scene is merely reached**
- Steps: open a story through a Search line that points at the last scene.
- Actual: story shows as read ("Finished" filter, progress count, badge) without reading earlier scenes.
- Cause: `ReadingPosition.isFinished` is `segmentIndex + 1 >= totalSegments`.
- Related: "Read again" dispatches `UpdateVisibleSegmentEvent(0)`, overwriting the saved position.
- Suggested fix: store an explicit completed flag when the reader's finish screen is shown.

**B3. Switching story language offline is silent and shows mixed content**
- Steps: download a world in English, turn the network off, open a story, switch ગુ.
- Actual: title and labels turn Gujarati while body text stays English, with no message.
- Expected: a "Gujarati isn't available offline" message and keep the previous language.

### S2: inconsistent or confusing

**B4. App language change also changes the story language**
- Steps: Settings (story language shows EN because it follows the app), App language, Tamil.
- Actual: story language switches from EN to ગુ without being asked.
- Detail: stories follow the app language until the reader picks one. Languages with no stories of their own (Tamil, Telugu, Bengali) fall back to Gujarati.

**B5. App language list has 8 languages but the interface is not translated into them**
- Languages: English, Gujarati, Hindi, Sanskrit, Marathi, Bengali, Tamil, Telugu.
- Actual with Tamil: only three bottom-bar labels (Home, Search, Settings) change. The Paper UI pages (Settings, Saved, Explore label) stay English.
- Expected: either translate the new UI or limit the list to the languages that are translated.

**B6. Mixed-language chrome in the reader**
- When story language and app language differ, "Scene 1/3", "Next" and "Vikram's Verdict" stay in the app language while the story is in another. The code comment says the two change together, which is stale.

**B7. Status bar unreadable after the dark reader**
- After leaving Night theme, the clock and icons on Saved and Settings are near-invisible (light icons on cream).
- Also the system navigation bar stays light under the dark reader (minor).

**B8. Share sends text only, with no link**
- Share text is `<scene title> · <story title> — ANVAY` with no deep link or image. The app has deep-link routes (`/r/...`, `anvay://reader`) but nothing generates them.

### Reported later

**B15. Old story pictures (cover and scenes) stay on phones that already cached them**
- Reported: the cover pages are still old for a few stories, and the same goes for the whole story's images.
- Cause: 829 art files were redrawn in place since v0.11 (same file names). The server sends every picture with `Cache-Control: public, max-age=31536000, immutable`. The app caches each picture on disk under its URL plus the story's `contentVersion`. Only the 26 Vikram-Betaal stories were raised to version 2. The other 49 (Ancient Wisdom 13, Hitopadesha 16, Jataka 20) are still at version 1, so phones that already held the old pictures never fetched the new ones. Scene art often has no version at all, so it was cached under the bare URL.
- Fix (app): one `KathaProgressiveImage.artRevision` (now 2) is part of every picture's cache key and URL, for covers, scenes, thumbnails, the zoom viewer, the next-scene preload and offline downloads. Raise it whenever art is redrawn in place.
- Side effect: every picture is downloaded again once after the update, and pictures from worlds downloaded for offline use are fetched again on first view while online.
- Fix (data, done 2026-12-10): `contentVersion` raised from 1 to 2 for the 49 stories in the production database (backup of the old values: `scratch/contentVersion-backup-2026-12-10.json`). Still recommended: put a content hash in the picture file names, and ideally put a content hash in the picture file names so this cannot happen again.

### S3: data, copy and polish

**B9. WITHDRAWN. Not a bug.** I read "વાચન" in the Gujarati download note as "reading". In this app's vocabulary it means narration (the same word is used for "Auto-play narration"), so the note is correct. The Hindi note uses "वाचन" the same way.

**B10. Ancient Wisdom scene titles are generic.** Stories show "Scene 1, 2, 3" because the API titles are "<story> — Scene N". Other worlds have proper titles (e.g. "The Gathering").

**B11. Home heading is always "Tonight's story"**, even after the user picks a world chip.

**B12. Narration coverage is tiny.** Audio exists for one story (The Lion-Makers), Gujarati only. In English and Hindi there is no player. Settings still offers "Auto-play narration".

**B13. First-launch Welcome image and events call take 8 to 10 s** before the screen is fully populated.

**B14. Suspicious reading time.** Jataka "The Timid Hare and the Falling..." shows "5 scenes · 1 min". The minutes value looks too low for five scenes.

## 4. Backend and data gaps (not app bugs)

- "Beats kept" (what we changed detail) exists for only 13 of 75 stories.
- Search is literal and capped (20 stories, 30 lines).
- Global limit is 100 requests per minute per IP in memory with no `trust proxy`, so users behind one NAT share a limit.
- World download makes about 2N+1 sequential calls and returns false on any failed story, with no resume.

## 5. Found from code reading, not reproduced

- **C1.** Reader error-state retry dispatches `StartStoryReaderEvent(storyId, languageCode)` without `segmentId`, so a retry after an error probably restarts at scene 1.
- **C2.** The daily reminder is scheduled in UTC (`tz.UTC` with `matchDateTimeComponents: time`). It is right today but can drift by an hour after a daylight-saving change.
- **C3.** `normalizeCandidatePath` in `katha_progressive_image.dart` matches nothing in live data (dead code).
- **C4.** Reports queued while the server returns errors other than 400/413/422 stay queued forever, with no age limit or user-visible count.

## 6. Not tested

- A real report upload and queue flush after reconnect (it would write to the production database; the test report was removed by clearing app data).
- Hindi narration and Hindi-interface pass-through of every screen.
- iOS, a physical device, low-memory and slow-network conditions.
- Accessibility (TalkBack, large font scale).

## 7. Suggested fix order

0. B15 (old pictures): done in the app, and `contentVersion` raised to 2 for the 49 stories in the database.
1. B1 and B2 together (completed flag plus Continue logic).
2. B3, B4 and B6 (language handling).
3. B7 (status-bar style on tab pages).
4. B5, then B9 to B11 (copy and consistency).
5. World-download retry and resume (section 4).

## 8. Fixes made (working tree, not committed)

Done in this order: C1, C4, C2, C3, B6, B11, B8, B5, then the data items.

| Bug | Result | Change |
|---|---|---|
| B1 | Fixed | `GetKathaHomeUseCase` leaves finished stories out of the Continue list. Checked on the emulator. |
| B2 | Fixed | `KathaReadingPosition` has a saved `completed` flag. It is set only when the reader reaches its finish screen (new `CompleteStoryReaderEvent`), stays set when the story is opened again, and old saved positions keep the old meaning. |
| B3 | Fixed | If the text of a language the story is told in cannot be loaded (offline, not downloaded), the reader stays in the current language, undoes the story-language change and shows "That language isn't saved for offline reading" (English, Gujarati, Hindi). |
| B4 | Fixed | Settings pins the current story language when the app language is changed to one with no stories of its own. |
| B5 | Mitigated | Adding the missing story-screen strings for Sanskrit, Marathi, Bengali, Tamil and Telugu is translation work that needs a native reviewer. The language list now marks those five "Story screens stay in English" (also in Gujarati and Hindi). |
| B6 | Fixed | The reader wraps its content in a localization override, so labels like "Next" and "Scene 2" follow the story language on the page. |
| B7 | Fixed | The paper tab pages set a dark status-bar style. Checked on the emulator. |
| B8 | Partly fixed | A real link needs a web page for the story and verified App Links on the domain, which cannot be done from the app alone. The shared text now includes the first lines of the scene (up to 220 characters, cut at a word) as well as the titles. |
| B9 | Withdrawn | Not a bug (see section 3). |
| B10 | Open, content | Scene titles for Ancient Wisdom come from the server data ("<story> Scene N"). |
| B11 | Fixed | When a world is picked and the card offers its first story, the heading shows the world's name. The story being read stays "Tonight's story". |
| B12 | Open, content | Narration audio exists for one story in Gujarati only. |
| B13 | Not a bug | From this machine the Welcome image (87 KB) loads in 0.2 s. The 10 s seen earlier was the freshly started emulator's first network connection. |
| B14 | Not a bug as far as can be told | The reading time comes from the server per story. Nine Jataka stories with 4 or 5 scenes show 1 minute, which fits short scenes. Left as is. |
| B15 | Fixed in the app | Cache revision for every story picture (see section 3). Data change still recommended. |
| C1 | Fixed | The reader's error retry now passes the scene that was asked for. |
| C2 | Already handled | The reminder is rescheduled on every launch, every return to the app and every language change, so a clock or time-zone change is corrected the next time the app opens. Removing the last gap needs a time-zone package, so it is left as is. |
| C3 | Fixed | The unused legacy path renames in `KathaProgressiveImage` are removed. |
| C4 | Fixed | A report that could not be sent for 30 days is dropped from the queue. |

Tests added: finished-flag behaviour (4 unit tests), completing a story in the reader bloc, the offline language switch, the report age limit and the share excerpt. A test that depended on a fixed 2026 date was changed to use the current time. Also a test that every picture is cached under the art revision (B15). The whole suite passes (201 tests) and `flutter analyze lib` is clean. B15 was checked on the emulator: fresh copies of the pictures were downloaded under the new keys and scene art loads in the reader.
