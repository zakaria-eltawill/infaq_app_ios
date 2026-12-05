# Fidelity side-by-sides

Each image puts a phone capture of the live web app (left) next to the iOS app on the same route (right),
both in light mode. The iOS side runs on mock data, so the cases, names and numbers differ. Compare the layout,
type, spacing, copy and states, not the content.

**The images are not in git.** The web captures come from the live account and show real case text,
so `docs/fidelity/*.png` is git-ignored, like `tools/discovery/screens/`. To make them on your machine:

```sh
# 1. iOS captures (about 3 minutes)
TEST_RUNNER_FIDELITY_DIR=/tmp/infaq-fidelity xcodebuild -project Infaq.xcodeproj -scheme Infaq \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -derivedDataPath build/dd test \
  -only-testing:InfaqUITests/FidelityCaptures/testCaptureAll
# 2. Pair them with the web captures in tools/discovery/screens/
swift tools/fidelity/compose.swift tools/discovery/screens /tmp/infaq-fidelity docs/fidelity
```

## Pairs

| Image | Web route | iOS launch |
|---|---|---|
| `login.png` | `/login` | signed out |
| `join_token.png` | `/join/:token` (invalid link) | `-open join:unknown` |
| `register_token.png` | `/register/:token` (invalid link) | `-open register:unknown` |
| `reset_token.png` | `/reset/:token` (invalid link) | `-open reset:expired` |
| `onboarding.png` | `/onboarding` | `-open onboarding` |
| `charter.png` | `/charter` | `-profile charter` |
| `complete-profile.png` | `/complete-profile` | `-profile incomplete` |
| `home.png` | `/home` | home tab |
| `cases.png` | `/cases` | cases tab |
| `cases_network.png` | `/cases/network` | «لوحة الشبكة» |
| `cases_done.png` | `/cases/done` | «المكتملة» |
| `cases_id.png` | `/cases/:id` (case under review) | `-open case:c-focus` (the focus case) |
| `cases_id_edit.png` | `/cases/:id/edit` (case under review) | `-open edit:c-g1` (a funded case: type and amount locked) |
| `cases_new.png` | `/cases/new` | `-open new-case` |
| `ledger.png` | `/ledger` | ledger tab |
| `me.png` | `/me` | me tab |
| `notifications.png` | `/notifications` | `-open notifications` |
| `guarantor.png` | `/guarantor` | `-open guarantor` |
| `committee.png` | `/committee` | committee tab |
| `committee_cases_id.png` | `/committee/cases/:id` | `-open review:c-r1` |

## Differences on purpose

- **Navigation is native.** Pushed pages use the iOS back button, swipe-back and a large title that collapses
  on scroll, instead of the web's header row with a chevron. Where the web adds a text button that goes back too
  («رجوع إلى الحالة», «رجوع إلى اللجنة»), the iOS back button covers it.
- **Liquid Glass** is used on the navigation layer only (tab bar, toolbar buttons). Content keeps the web's
  flat paper cards.
- **Dialogs.** Simple confirmations («تسحب التعديل؟», «نبدأ من جديد؟», «وصلك مبلغ مختلف؟») are system alerts;
  the admin and contribution dialogs are sheets.
- **Status bar.** The iOS captures include the system status bar; the web captures don't.

## No web capture

The captured account (MEMBER + COMMITTEE) could not reach these, or had no data for them. They were built from the
web bundle's source and copy only: `/admin`, `/committee/cases/:id/change`, `/committee/cases/:id/story`,
the guarantor's delivery and impact reports, the completion ceremony, the case editor's saved state, and the
committee's emergency and focus actions.
