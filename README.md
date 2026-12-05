# إنفاق — Infaq for iOS

A native SwiftUI port of [infaaq.ly](https://infaaq.ly), a giving circle where members fund one *focus case* at a time and every grain («حبّة») is accounted for. This is the **front end only**: every screen runs against an in-memory mock backend behind service protocols, ready for a live API client.

- iOS 17+ (Liquid Glass on iOS 26, with material fallbacks before that)
- Arabic only, right-to-left, light and dark
- No third-party packages

## Getting started

Requirements: Xcode 26 and [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```sh
xcodegen generate        # project.yml is the source of truth; re-run after adding files
open Infaq.xcodeproj     # scheme "Infaq", run on an iPhone simulator
```

The app starts on the login screen. The mock accepts any non-empty username and password.

### Launch arguments

Set these in *Edit Scheme → Run → Arguments*. The UI tests use them too.

| Argument | Effect |
|---|---|
| `-uiTestSignedIn` | Start signed in |
| `-uiTestEmpty` | Empty circle (no cases), like the live circle at launch |
| `-uiTestReset` | Clear stored state (drafts, theme) and skip the splash wait. Also turns off iOS strong-password autofill, which would overwrite typed test passwords |
| `-caseLimit <n>` | Mock limit on cases a member can guarantee at once (default 2; `1` shows the «بين يديك…» block in the wizard) |
| `-profile incomplete` / `charter` | Signed-in user who still has to complete their profile / sign the charter |
| `-role COMMITTEE` / `ADMIN` / `AUDITOR` | Sign in with that role (adds the «اللجنة» tab) |
| `-theme light` / `dark` | Force a theme |
| `-tab cases` / `ledger` / `committee` / `me` | Open on a tab |
| `-open case:<id>` / `notifications` / `guarantor` / `delivery:<id>` / `outcome:<id>` / `review:<id>` / `complete:<id>` | Deep entry. Mock ids: `c-focus`, `c-q1`, `c-q2`, `c-n1`, `c-g1`, `c-done`, `c-r1`, `c-r2` |
| `-open new-case` | Opens the new-case wizard |
| `-open edit:<id>` | Opens the case editor (the guarantor's own cases: `c-n1`, `c-g1`) |
| `-open admin` | Admin page (launch with `-role ADMIN`) |
| `-open change:<id>` / `story:<id>` | Committee: a case's edits (`c-q1` has one waiting) / an impact story (`c-done2` waits for publishing) |
| `-open join:<token>` / `register:<token>` / `reset:<token>` / `onboarding` | Invite, registration, password reset, onboarding. Mock tokens: any token is valid; for invites `expired`, `used`, `revoked`, `unknown` and `fail` show those states, and for reset `expired` is invalid. The usernames `adam` and `taken` are already in use |

**Developer menu:** triple-tap the logo. It switches role and sample data set, makes the next request fail, and changes the theme.

## Project layout

```
Infaq/
  App/            entry point, AppState (session, tabs, navigation paths, launch args)
  Core/           models, formatters (Arabic plurals, dates, money), Qur'an verses
  Data/           service protocols + AppConfig (.mock / .live); Mock/MockBackend
  DesignSystem/   tokens, typography, Liquid Glass + motion (Glass.swift), components, brand art
  Features/       one folder per area: Auth, Home, Cases, Ledger, Me, Notifications, Guarantor, Committee, Shell
  Resources/      fonts (+ OFL licences), asset catalog (SVG icons), ar.lproj
InfaqUITests/     end-to-end flows against the mock
docs/             Phase 1 discovery: design spec, screens, navigation, API contract, open questions
tools/discovery/  read-only capture and SVG-export scripts used for Phase 1
```

**Architecture.** MVVM with `@Observable`. Views get `AppState` from the environment, and AppState owns `Services`, which holds one protocol per API area (`AuthService`, `CaseService`, `ContributionService`, `CircleService`, `NotificationService`, `GuarantorService`, `CommitteeService`). `AppConfig.dataSource` chooses the implementation. Only `.mock` exists today; a live `URLSession` client will implement the same protocols (see `docs/API_CONTRACT.md`).

**Landing.** Signed-out screens follow `AppState.authRoute` (login, join, register, reset). After sign-in the web's landing rule applies:
- an incomplete profile goes to «أكمل بياناتك»
- a pending charter goes to the charter screen, then onboarding
- otherwise the user goes home

Registering also leads to onboarding. `onOpenURL` handles `https://infaaq.ly/join/…`, `/register/…` and `/reset/…`. Those links will open the app only after the Associated Domains entitlement and the site's `apple-app-site-association` file are set up. Both need the Apple team ID.

**Navigation.** A native `TabView` holds one `NavigationStack` per tab, driven by `AppState.paths`, so deep links and programmatic pops are just array edits. The completion ceremony is a full-screen cover outside the shell, as on the web.

## Design

The **content** (cards, colours, type, every Arabic string) follows the web app's phone layout; `docs/DESIGN_SPEC.md` has the tokens. The **platform layer** follows Apple's design guidelines:

- **Liquid Glass on the navigation layer only.** This covers the tab bar (it stays put while you scroll), the toolbar buttons, the system back button with swipe-back, and the floating «سجّل مساهمتك» action. Before iOS 26 these use materials. See `DesignSystem/Glass.swift`.
- **Large titles** in the brand display face on pushed screens.
- **Motion:**
  - an animated splash: the ear of wheat grows grain by grain, then morphs into the login header
  - springs for presses and selection
  - staggered rise-in and scroll-edge depth on cards
  - grains that grow in
  - numbers that roll when they change
  - a zoom transition from a case card to its detail (iOS 18+)
  - the bell rings when a notification arrives
- **Haptics** for tab changes, segments, toggles, successful confirmations and submissions.
- Every animation respects **Reduce Motion**. Colours have **Increase Contrast** variants.

### RTL notes

- The app declares only the `ar` localization, and its UIKit chrome is forced RTL.
- Brand art (Sunbula, logo) is absolute SVG geometry, so it is pinned to LTR. Otherwise SwiftUI mirrors `.position`.
- `Text("\(a) · \(b)")` is a `LocalizedStringKey`. Its arguments get bidi isolates, and a template with no Arabic letters of its own lays out LTR (reversed). Use `Text(verbatim:)` for those.

### Fonts

| Role | Web | App (fallback in a fresh clone) |
|---|---|---|
| Display | Thmanyah Serif Display | Thmanyah Serif Display (Markazi Text, OFL, scaled ×1.12) |
| Body | Thmanyah Sans | Thmanyah Sans (Noto Sans Arabic, OFL) |
| Figures | Noto Sans Arabic | Noto Sans Arabic |
| Qur'an | Amiri | Amiri (OFL) |
| Wordmark | Alexandria | Alexandria (OFL) |

**Thmanyah** (by Thmanyah, https://font.thmanyah.com) is free to use in apps, but its licence forbids hosting or
redistributing the font files and modifying or converting them. So **the files are not in this repository.** To build
with Thmanyah:

1. Download the official package from https://font.thmanyah.com.
2. Copy these five OTFs, unchanged, into `Infaq/Resources/Fonts/Thmanyah/` (git-ignored):
   `thmanyahsans-Regular.otf`, `thmanyahsans-Medium.otf`, `thmanyahsans-Bold.otf`,
   `thmanyahserifdisplay-Medium.otf`, `thmanyahserifdisplay-Bold.otf`.
3. Build. A build phase copies them into the app bundle, and `Typo.useThmanyah` registers them at launch.

Without the files, the app builds and runs with the OFL fallbacks above. Weights map like the web's `@font-face`
ranges: Sans Regular up to 450, Medium up to 650, Bold above; Serif Display Medium up to 650, Bold above.
Thmanyah's own line height is 1.25×, so the root view adds 8 pt between wrapped lines to match the web's 1.8–1.9× body text.

## Tests

```sh
xcodebuild test -project Infaq.xcodeproj -scheme Infaq -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

Fifteen flows, all against the mock:
- login validation and sign-in
- invite → register → charter (scroll, then hold to sign) → profile → onboarding → home
- a taken or malformed username, flagged while typing
- an expired invite
- completing an incomplete profile
- signing a pending charter, then swiping onboarding in RTL
- password reset, then back to login
- a network offer sent to the guarantor
- the new-case wizard, all five steps through the two-second hold, then «ضماناتي»
- the wizard blocked at the guarantee limit
- a case edit sent to the committee, then withdrawn
- editing the bank account (IBAN shape and checksum)
- admin: an invite link, the committee-minimum rule on roles, pausing a member
- the committee approving a guarantor's edit, publishing an impact story, flagging and approving an emergency
- tabs and case segments
- the contribution sheet
- delivery report → impact report → completion ceremony
- committee scoring → approval
- the dark-mode switch

## Status

Built:
- animated splash and login
- invite (join), registration (account, charter with hold-to-sign, profile), password reset
- onboarding (four screens), the charter gate and complete-profile
- the network offer sheet
- the new-case wizard (five steps, autosaved draft, hold-to-sign trust certificate)
- case editing (track and amount locks, edits waiting for the committee, withdrawing an edit)
- home with the contribution sheet
- cases (queue, network, completed) and case detail
- ledger
- my circle and the charter sheet
- notifications
- the guarantor's cases (confirmations, offers, bank account with editing and IBAN checks), delivery and impact reports
- the completion ceremony
- the committee board and case review (scoring, decision, emergency escalation, publishing or demoting the focus case, moving a case to delivery)
- committee review of guarantors' edits (word-level diff) and of impact stories
- admin: invite links, invites list, members with roles, password-reset links, pause / remove / reactivate

Every screen in `docs/SCREENS.md` is ported. Side-by-sides against the live web app are described in
[`docs/fidelity/`](docs/fidelity/README.md); the images themselves stay on your machine because the web side
shows real case text.

Still open: live API clients (`AppConfig.dataSource = .live`
still uses the mock).

## Data and privacy

- The mock's case texts and names are **sample data** written for development. They are not copied from the live site.
- Captures of the live account in `tools/discovery/screens/` are git-ignored because they contain real case text.
- The live site's own code and icons, and the Thmanyah font files, are kept locally for reference and are not published. The paths are in `.gitignore`. The app doesn't need them to build.
- No credentials are stored anywhere in this repository.
