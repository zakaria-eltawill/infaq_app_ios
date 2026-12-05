# Open questions — Phase 1

Answers needed before (or early in) Phase 2. Each item says what the bundle shows and what I propose by default.

## Fonts & licensing
**Q1. Thmanyah font licence for an iOS app.** — **Resolved (2026-12-05):** the official FAQ confirms the font is free
in apps; the licence allows embedding in a compiled, packaged app and forbids hosting the files or modifying them. The
app now uses the official, unmodified OTFs, which stay out of git and are copied in at build time (README → Fonts).
Original question: The site's `fonts.css` says "Since 2026-12-03 Thmanyah (licensed) is
the display/UI face". Thmanyah's public FAQ (per search snippets; the page itself refuses automated reads, so please
verify in a browser: https://ask.thmanyah.com/hc/en-001/articles/45993930027281-Thmanyah-Font-for-Everyone) says the
font is free for personal and commercial use **including apps**, but **forbids redistributing the font files,
modifying or renaming them, or creating derivatives**. Two consequences:
- Bundling the TTF/OTF inside the `.ipa` is normally treated as embedding, not redistribution, but the FAQ wording is
  not explicit. Please confirm with Thmanyah (or the licence text you hold) that app embedding is allowed.
- Converting the site's woff2 files to TTF could count as "modifying". Use the official TTF/OTF download instead.
  Default if unconfirmed: build with the OFL fallbacks (Markazi Text + Noto Sans Arabic) behind a one-line switch.

**Q2. Alexandria weights.** Only the 700 file ships; the «INFAQ» line asks for 500. Match the web (700) or use the real
Alexandria Medium (OFL)? Default: match the web.

## Scope differences from the brief (the bundle wins unless you say otherwise)
**Q3. Navigation.** Phone tab bar is «الرئيسية · الحالات · السجل · [اللجنة] · دائرتي». «ضماناتي» is not a tab — it
opens from «دائرتي». The brief implied a guarantees tab. Default: match the web.
**Q4. Home greeting** («صباح النور يا …», «بذرة واحدة، مكان واحد») is desktop-only; the phone shows logo + bell.
Default: match the phone web (no greeting).
**Q5. Install sheet** («ثبّت إنفاق على شاشتك») is a web-only PWA prompt. Default: drop it in the native app and show
only the «نذكّرك حين تُفتح الدورة؟» dialog, mapped to the iOS notification permission.
**Q6. Push.** The backend only has Web Push endpoints (VAPID key, `push-subscriptions`). Native needs an APNs device
token endpoint. Phase 2 mocks it; who adds `POST /notifications/apns-tokens` (name TBD)? Also the "denied" copy says
«من إعدادات المتصفح» — native wording needed (e.g. «من الإعدادات»). Please give the exact copy.
**Q7. Session on iOS.** Web uses an httpOnly refresh cookie that **rotates on every refresh** (re-using an old one
kills the session — observed during capture). Keep cookies in `HTTPCookieStorage`, or should the backend issue a
refresh token for Keychain? Affects the live data source only.
**Q8. Universal Links** for `https://infaaq.ly/join/*` and `/reset/*` need an `apple-app-site-association` file on
the server (team ID + bundle id `ly.infaaq.app`). Confirm the bundle id and who deploys the file.
**Q9. Ledger** has no "my contributions" — they live in «دائرتي» `#contributions`. Default: match the web.
**Q10. Onboarding** is 4 screens and contains no install/notification step. Default: match the web.
**Q11. Evidence** is text-only; there is no upload anywhere. Default: text only.
**Q12. API verbs** differ from the brief: `PATCH cases/{id}/status`, `PATCH users/me/bank-account`,
`PUT cases/{id}/outcome-story`, guarantor edits via `PUT/DELETE cases/{id}/content…`. API_CONTRACT.md follows the bundle.

## Things the captured account could not show
**Q13.** The captured account is MEMBER + COMMITTEE in a circle with no cases yet. So the following were documented
from the bundle only, with no live screenshot: focus hero, contribution sheet, case detail (every status), guarantor
cards, delivery/outcome reports, completion ceremony, committee case/change/story, `/admin`. For fidelity
side-by-sides in Phase 2, could you either (a) point me to a staging circle with data, or (b) accept bundle-derived
mocks verified against the web app rendered with mocked API responses (route interception, still read-only)?
Default: (b) — Playwright serves the mock JSON to the real web bundle, so both sides render the same data.
**Q14.** `/admin` needs an ADMIN account. Same options as Q13.

## Privacy
**Q15.** Screenshots of your live account show real names/amounts where present. They are committed to the local
repo only (no remote). OK to keep them in git, or move `tools/discovery/screens/` to `.gitignore`?
