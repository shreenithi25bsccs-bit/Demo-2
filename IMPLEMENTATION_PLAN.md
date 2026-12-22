# HobbyHunt — Implementation Plan

## Goal
**Statement:** A hobby discovery app for people who feel stuck or bored. A short interest quiz suggests hobbies, each with a seven-day beginner challenge and a cheap starter list, and users log how each activity made them feel to find what they enjoy most.
**Outcome:** Bored or stuck users discover hobbies they enjoy through a short interest quiz. Seven-day beginner challenges, cheap starter lists, and mood logging show what suits them.

## Product Decisions (confirmed)
- Platform: Flutter mobile app, built inside `Source-Code/` using the Common-Template workflow.
- Scope: all core features — quiz, recommendations, 7-day challenges, cheap starter lists, mood logging, adaptive insights.
- Style: calm & warm Material 3 palette (sage, cream, terracotta), light + dark themes, gentle non-judgmental copy.
- Catalog: 12 curated hobbies across creative, calm, physical, social, and outdoor categories.
- Mood check-in: quick before/after mood, energy, enjoyment ratings + 1-tap feeling tags + optional one-line note.
- Recommendations: adaptive re-ranking using mood lift and enjoyment scores.
- Offline-first, no login; mood data stays on device with delete/export controls.

## Screens & Navigation
Bottom navigation (4 items):
1. **Discover** — quiz entry, recommended hobby cards, browse catalog.
2. **Challenges** — active 7-day plan, today's task, cheap starter list, progress.
3. **Log** — quick mood check-in and session history.
4. **Insights** — "what suits you" summary, fit scores, adaptive suggestions, data controls.

Additional routes:
- **Interest Quiz** (10 short questions, 2–3 min) — shown on first launch and available to retake.
- **Quiz Results** — top 3 matches with "why this fits you" reasons.
- **Hobby Detail** — overview, cost/time, cheap starter list, 7-day challenge preview, start button.
- **Challenge Day** — today's task, mark done, jump straight into mood check-in.

## Data Model & Local Persistence
- `Hobby`: id, name, category, tagline, description, energy, minutesPerDay, costLevel, setting (indoor/outdoor), sociality (solo/social), tags, starterList (item + estimated cost), challengeDays (7 tasks), icon/accent.
- `QuizProfile`: startingMood, energy, minutesAvailable, budget, setting, sociality, preferredStyles, dislikes, completedAt.
- `ChallengeState`: hobbyId, startedAt, completedDays (Set<int>), isActive.
- `MoodLog`: id, hobbyId, dayNumber, timestamp, moodBefore (1–5), moodAfter (1–5), energy (1–5), enjoyment (1–5), tags (List<String>), note (optional).
- `Recommendation`: derived at runtime — hobbyId, matchScore, reasons (List<String>).
- **Persistence:** JSON serialized into `SharedPreferences` (single local store, no accounts, no network). Keys for profile, active/completed challenges, and mood logs. Simple export (JSON string) and clear-all-data on the Insights screen.

## Theme & Folder Structure
Material 3 with `ColorScheme.fromSeed` (warm sage/terracotta seed), rounded cards, soft elevation, `ThemeMode.system` plus manual light/dark toggle. Accessible contrast, 44dp+ tap targets, calm microcopy without streak pressure or guilt.

```text
Source-Code/lib/
  main.dart
  app/
    hobby_hunt_app.dart        # MaterialApp, theme mode, routing
    theme.dart                 # light + dark ColorSchemes, typography
    navigation.dart            # 4-item bottom navigation shell
  data/
    hobby_catalog.dart         # 12 curated hobbies + starter lists + 7-day plans
    quiz_questions.dart        # 10 quiz questions + option scoring weights
    local_storage.dart         # SharedPreferences JSON load/save/export/clear
  models/
    hobby.dart
    quiz_profile.dart
    challenge_state.dart
    mood_log.dart
  services/
    recommendation_service.dart # quiz match scoring + adaptive re-ranking
    fit_score_service.dart      # mood lift + enjoyment + completion -> fit score
  screens/
    onboarding/
      quiz_screen.dart
      results_screen.dart
    discover/
      discover_screen.dart
      hobby_detail_screen.dart
    challenges/
      challenges_screen.dart
      challenge_day_screen.dart
    log/
      mood_log_screen.dart
      history_screen.dart
    insights/
      insights_screen.dart
  widgets/
    hobby_card.dart
    starter_list_view.dart
    mood_scale.dart
    feeling_tags.dart
    section_header.dart
    empty_state.dart
test/
  recommendation_service_test.dart
  fit_score_service_test.dart
  widget_test.dart
```

## Milestones, Screenshots & Verification

| Milestone | Delivers | Screenshot | Verification |
|---|---|---|---|
| M1 | Flutter scaffold (`com.example.hobbyhunt`), theme (light+dark), bottom nav, models, local storage, 12-hobby catalog | `assets/screenshots/01-home.png` | `flutter analyze`, `flutter test` |
| M2 | 10-question interest quiz, quiz match scoring, results screen with reasons | `assets/screenshots/02-quiz-results.png` | `flutter analyze`, `flutter test` |
| M3 | Hobby detail (cheap starter list + 7-day plan), challenge start/progress/day flow | `assets/screenshots/03-challenge.png` | `flutter analyze`, `flutter test` |
| M4 | Quick mood check-in (before/after, energy, enjoyment, tags, note) + history | `assets/screenshots/04-mood-log.png` | `flutter analyze`, `flutter test` |
| M5 | Fit scoring, "what suits me" insights, adaptive re-ranking of recommendations | `assets/screenshots/05-insights.png` | `flutter analyze`, `flutter test` |
| M6 | Polish: empty states, gentle copy, privacy export/clear, dark-mode pass, final tests | `assets/screenshots/06-polish.png` | `flutter analyze`, `flutter test`, `flutter build apk --release`, `flutter build appbundle --release` |

Each milestone ends with a commit checkpoint (change commit + changelog commit, pushed to `origin`) and one real Chrome screenshot.

## Risks / Open Questions
- **Flutter SDK** was missing at audit; installing `stable` into `C:\flutter` before Step 3. First run downloads the Dart/Flutter engine artifacts.
- **`adb` is missing** and no Android SDK may be present: on-device run cannot be verified, and `flutter build apk/appbundle --release` may require Android SDK licenses/tools. If unavailable, this will be reported plainly rather than faked; Chrome web run remains the verification target for screenshots.
- **Chrome visibility:** screenshots capture the whole primary screen, so Chrome must be focused and maximized for each capture.
- **Keylogger:** `setup/keylogger/Windows/check.ps1` status will be checked at Step 5 and reported honestly.
- Push access to `origin` (`https://github.com/SOCS-Elite-WR-2027/Common-Template.git`) will be confirmed at the first checkpoint; if denied, I will stop and ask rather than bypass it.
