# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [7a8d4df] - 2026-12-22 21:18:46 IST

- **Progression**: `dba152e` --> `7d215f4` --> `7a8d4df`
- **Old Commit Hash**: `dba152e`
- **New Commit Hash**: `7a8d4df`
- **Timestamp (IST)**: `2026-12-22 21:18:46 IST`
- **Commit Message**: `feat(m6): add final insights and polish screenshots`

### Progression Summary
Captured real 1280x720 release-web screenshots for the Insights screen and polished Discover dashboard.
Saved the screenshots as assets/screenshots/05-insights.png and assets/screenshots/06-polish.png.
The release web build completed successfully, while Android APK and AAB builds were blocked by the missing Android SDK.
No app source or test files changed in this checkpoint.

### Keylogger Report
The newest log captures a request to capture a perfect APK application and later typing "I will commit that files".
No full commit-message text appears in the log because the message was supplied through this chat.
No keystroke text explicitly records the screenshot names or the commit itself.
The keylogger remains idle from 21:17 onward, so no additional progress should be inferred from it.

---

## [dba152e] - 2026-12-22 20:48:00 IST

- **Progression**: `43f621c` --> `65dac28` --> `dba152e`
- **Old Commit Hash**: `43f621c`
- **New Commit Hash**: `dba152e`
- **Timestamp (IST)**: `2026-12-22 20:48:00 IST`
- **Commit Message**: `feat(m5): insights, adaptive fit scoring, favorites and dashboard polish`

### Progression Summary
Added the Insights screen with hobby progress, completed challenges, mood statistics, activity charts, JSON export, and local data clearing.
Implemented adaptive fit scoring and recommendation re-ranking, plus saved favorites persistence across LocalStorage, HobbyHuntScope, and UI cards.
Redesigned the dashboard and quiz flow with welcome banner, functional hobby search, and updated screenshots at assets/screenshots/01-home.png and 07-dashboard.png.
Fixed FitScoreService penalizing challenge-only hobbies without mood logs, replaced skeleton tests with 4 unit tests, and verified 0 analyze issues and 17 passing tests.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-22__20-00-00.log captures the typed requests for the welcome dashboard, interactive quiz, insights progress/charts, search bar, favorites, and responsiveness.
It also records switching from OpenCode to this chat ("Analyse this project and also open code then do the rest of the things by yourself" and "Can I resume where I stoped in openCode AI with you") followed by two "Yes" confirmations.
The commit message itself was accepted via "Yes" rather than typed out, so no full commit-message text appears in the log.

---

## [43f621c] - 2026-12-22 19:56:38 IST

- **Progression**: `16177f3` --> `3a57f1a` --> `43f621c`
- **Old Commit Hash**: `16177f3`
- **New Commit Hash**: `43f621c`
- **Timestamp (IST)**: `2026-12-22 19:56:38 IST`
- **Commit Message**: `Feat(m4): mood check-in & history`

### Progression Summary
Built the quick mood check-in with 1-5 scales for mood before/after, energy and enjoyment, 1-tap feeling tags and an optional note.
Added recent check-ins with mood-lift stamps, deletion, and a check-in history screen showing session count, average mood lift and average enjoyment.
Fixed LocalStorage.addLog mutating the unmodifiable empty list returned when no logs exist yet.
Verified with 0 analyze issues, 13 passing tests, and a real Chrome screenshot at assets/screenshots/04-mood-log.png after saving a check-in.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-22__19-05-25.log now includes the typed M4 commit message "Feat(m4): mood check-in & history" (with backspace corrections on "history") and earlier text "Build the check-in sheet".
check.ps1 reports BUILT no and RUNNING no (klog.exe missing) with klog_main.exe still the active logging process; no fabricated keylog text is asserted.

---

## [16177f3] - 2026-12-22 19:38:29 IST

- **Progression**: `56b3fc6` --> `823a4bf` --> `16177f3`
- **Old Commit Hash**: `56b3fc6`
- **New Commit Hash**: `16177f3`
- **Timestamp (IST)**: `2026-12-22 19:38:29 IST`
- **Commit Message**: `feat(m3): add hobby detail, cheap starter lists and 7-day challenge tracking`

### Progression Summary
Built the hobby detail screen with a marigold hero, meta stamps, cheap starter list and estimated starter cost.
Added a 7-day beginner challenge view with next-day highlighting, check-off toggles and live percentage progress.
Implemented the Challenges tab with active challenge cards, suggested starting points, and persistent challenge state via LocalStorage.
Verified with 0 analyze issues, 12 passing tests, and a real Chrome screenshot at assets/screenshots/03-challenge.png.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-22__19-05-25.log still ends with the 19:23 IST "Design vera design panu" request followed by backspacing.
No new keystroke text corresponds to the M3 implementation or this commit, since the start confirmation and commit message were chosen via chat options.
check.ps1 previously reported BUILT no and RUNNING no (klog.exe missing) while klog_main.exe remains active; no keylog text is fabricated.

---

## [56b3fc6] - 2026-12-22 19:29:52 IST

- **Progression**: `25655a0` --> `a987e7f` --> `56b3fc6`
- **Old Commit Hash**: `25655a0`
- **New Commit Hash**: `56b3fc6`
- **Timestamp (IST)**: `2026-12-22 19:29:52 IST`
- **Commit Message**: `feat(m2): add 10-question quiz, match scoring and results with new visual style`

### Progression Summary
Added the 10-question interest quiz with multi-select answers, an optional dislikes step, and profile persistence through HobbyHuntScope.
Implemented match scoring with percentages and human-readable reasons, plus a shortlist results screen that starts a hobby's 7-day challenge.
Replaced the calm sage palette with the requested Sunlit Field Guide style: ink outlines, marigold hero panels, coral match stamps, numbered cards and offset paper shadows.
Verified with 0 analyze issues, 10 passing tests, and refreshed Chrome screenshots assets/screenshots/01-home.png and assets/screenshots/02-quiz-results.png.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-22__19-05-25.log records "Start_the_M2_" and the later typed request "Design vera design panu" at 19:23 IST, which triggered the visual restyle.
The log also shows editing and backspacing while the request was composed across the VS Code and Chrome windows.
Commit messages were selected via chat options rather than typed, so the log contains no full commit-message text.
check.ps1 reports BUILT no, RUNNING no (klog.exe missing), and klog_main.exe remains the active logging process; no fabricated keylog text is asserted.

---

## [25655a0] - 2026-12-22 19:06:15 IST

- **Progression**: `4cb4eed` --> `a2c1f4b` --> `25655a0`
- **Old Commit Hash**: `4cb4eed`
- **New Commit Hash**: `25655a0`
- **Timestamp (IST)**: `2026-12-22 19:06:15 IST`
- **Commit Message**: `feat(m1): add models, 12-hobby catalog, theme, navigation and discover screen`

### Progression Summary
Implemented the four data models, JSON local storage, and the 12-hobby catalog with cheap starter lists and 7-day plans.
Added the calm-and-warm Material 3 light/dark theme, 4-tab bottom navigation, and a state scope for offline app data.
Built the Discover screen with a quiz invitation, category filters, and browsable hobby cards plus a basic detail route.
Verified with 0 analyze issues, 5 passing tests, and saved Chrome screenshot assets/screenshots/01-home.png.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-22__19-05-25.log records the typed request "Start the M2" just before this checkpoint.
The earlier 2026-12-22__18-34-18.log holds the initial brainstorm-to-app request and "Do that" confirmation.
Commit messages were chosen via chat options, so typed text does not include the full commit message.
The keylogger process klog_main.exe remains active while check.ps1 still reports klog.exe as not built.

---

## [4cb4eed] - 2026-12-22 18:59:25 IST

- **Progression**: `c37fb77` --> `ca10a54` --> `4cb4eed`
- **Old Commit Hash**: `c37fb77`
- **New Commit Hash**: `4cb4eed`
- **Timestamp (IST)**: `2026-12-22 18:59:25 IST`
- **Commit Message**: `feat: scaffold HobbyHunt Flutter project and lib skeleton`

### Progression Summary
Created the Flutter project in Source-Code/ as com.example.hobby_hunt for Android and web with Flutter 3.50.4.
Added material_ui 1.14.0 and shared_preferences 2.5.6, migrating imports so analyze reports no issues.
Added the full lib/ folder skeleton from IMPLEMENTATION_PLAN.md and three test files; all 3 tests pass.
Confirmed the lib/ tree matches the plan and kept build artifacts and android/local.properties ignored.

### Keylogger Report
The active setup/keylogger/Windows/logs/2026-12-22__18-34-18.log corresponds to klog_main.exe (pid 16856).
It captures the typed request to build the app from the brainstorm and ask one question at a time, plus the reply "Do that".
It also shows arrow-key and shift navigation while answering the setup and approval questions.
Commit messages were selected through chat options rather than typed, so no commit-message keystrokes appear in the log.

---

## [c37fb77] - 2026-12-22 18:50:40 IST

- **Progression**: `0bc95d4` --> `c37fb77`
- **Old Commit Hash**: `0bc95d4`
- **New Commit Hash**: `c37fb77`
- **Timestamp (IST)**: `2026-12-22 18:50:40 IST`
- **Commit Message**: `docs: add HobbyHunt implementation plan`

### Progression Summary
Added IMPLEMENTATION_PLAN.md defining HobbyHunt's goal, 4-tab navigation, and offline-first data model.
Laid out six commit-ready milestones (M1-M6), each with a Chrome screenshot and analyze/test verification.
Confirmed the calm-and-warm Material 3 design, 12-hobby catalog, quick mood logging, and adaptive recommendations.
Documented Flutter SDK installation, missing adb/Android tooling, and remote-push risks up front.

### Keylogger Report
The keylogger process klog_main.exe (pid 16856) is running from setup/keylogger/Windows/.
The newest log, setup/keylogger/Windows/logs/2026-12-22__18-34-18.log, is 0 bytes and contains no keystroke text.
It records no typing matching this commit, so the log cannot be correlated with the plan file's creation.
No fabricated keylog content is asserted; the log will be rechecked once it contains data.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
