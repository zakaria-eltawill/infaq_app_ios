# Infaq — Navigation (phone)

Source: the router and guards at the end of the bundle (`app.js` ≈ 12800–13043) and the app shell `Xo`.

## Landing logic

`Ar(user)` = `profileComplete ? (needsCharterAcceptance ? /charter : /home) : /complete-profile`.
`/` sends a signed-in user to `Ar(user)` and everyone else to `/login`.

```mermaid
flowchart TD
  start([Launch]) --> splash[Splash<br/>surface-green, lockup, 3 dots]
  splash -->|refresh fails| login[/login/]
  splash -->|signed in| land{Ar user}
  invite([Invite link]) --> join[/join/:token/]
  join -->|valid · «انضم إلى الدائرة»| reg1[/register/:token #1 حسابك/]
  join -->|used · «لديّ حساب — ادخل»| login
  reg1 -->|«التالي: الميثاق»| reg2[#2 الميثاق · hold 1.25 s]
  reg2 --> reg3[#3 «أكمل بياناتك» · «أنشئ حسابك»]
  reg3 --> onb[/onboarding/ 4 screens]
  reset([Reset link]) --> resetp[/reset/:token/] -->|«تسجيل الدخول»| login
  login -->|«ادخل»| land
  land -->|profile incomplete| cp[/complete-profile/] --> land
  land -->|charter pending| charter[/charter/ hold 1.25 s] --> home
  land -->|ok| home
  onb -->|«ابدأ» / «تخطَّ»| home
```

## Guards

| Guard | Applies to | Rule |
|---|---|---|
| public | `/join/:token`, `/login`, `/register/:token`, `/reset/:token` | none |
| `rd` | `/complete-profile` | no user → `/`; profile complete → `Ar(user)` |
| `Td` | `/charter` | no user → `/`; profile incomplete → `/complete-profile`; charter already accepted → `/onboarding` |
| `xd` | every member route below | loading → splash; no user → `/`; `Ar(user) ≠ /home` → `Ar(user)` |
| `Sd` | `/committee/**` | `xd` + role COMMITTEE or ADMIN, else `/home` |
| `Ed` | `/admin` | `xd` + role ADMIN, else `/home` |
| report guard `zu` | `/guarantor/cases/:id/delivery\|outcome` | must be the case's guarantor and status allowed (delivery: DELIVERING or NETWORK+APPROVED; outcome: RESOLVED), else `/guarantor` |
| ceremony | `/cases/:id/complete` | status ≠ CLOSED → `/home` |

Redirects: `/cases/:id/guarantor-tools` → `/guarantor`; `*` → `/`.

## Tab bar and stacks

Bottom tab bar (fixed, hidden on `hideTabs` screens): **الرئيسية · الحالات · السجل · [اللجنة] · دائرتي**.
«اللجنة» shows only for COMMITTEE/ADMIN. «ضماناتي» is **not** a tab: it is reached from «دائرتي», and «دائرتي»
stays highlighted while it is open. Screens with a back header show `‹ title`; root tabs show the logo + bell header.

```mermaid
flowchart LR
  subgraph T1[الرئيسية]
    home[/home/] -->|«سجّل مساهمتك»| csheet((Contribution sheet))
    home -->|awaiting card «اكتب تقرير التسليم»| deliv
    home -->|«لحظة الاكتمال»| ceremony[/cases/:id/complete/]
    home -->|«اطرح حالة»| wiz
    home -->|bell| notif[/notifications/]
    csheet -->|«عرض مساهماتي»| mecontrib[/me#contributions/]
    csheet -->|«تمّ»| prompt((Reminder prompt<br/>install sheet on iOS web))
  end
  subgraph T2[الحالات]
    cases[/cases · /cases/network · /cases/done/] -->|card| detail[/cases/:id/]
    cases -->|«أقدر أعاون»| offer((Offer sheet))
    cases -->|«اطرح حالة»| wiz[/cases/new/:step 1…5/]
    detail -->|FOCUS «سجّل مساهمتك»| csheet2((Contribution sheet))
    detail -->|own case «عدّل الحالة»| edit[/cases/:id/edit/]
    wiz -->|hold 2 s| wizdone[«وصلت الحالة إلى اللجنة»] -->|«العودة لضماناتي»| guar
  end
  subgraph T3[السجل]
    ledger[/ledger/] -->|month chips| ledger
  end
  subgraph T4[اللجنة]
    com[/committee/] --> ccase[/committee/cases/:id/]
    com --> cchange[/committee/cases/:id/change/]
    com --> cstory[/committee/cases/:id/story/]
    ccase -->|«سجل التعديلات»| cchange
  end
  subgraph T5[دائرتي]
    me[/me/] -->|«التنبيهات»| notif
    me -->|«ضماناتي»| guar[/guarantor/]
    me -->|«اللجنة — المراجعة والتقييم»| com
    me -->|«الإدارة — الدعوات والأعضاء»| admin[/admin/]
    me -->|«اقرأ الميثاق»| chsheet((Charter sheet))
    guar -->|«عدّل الحالة»| edit
    guar -->|«اكتب تقرير التسليم» / «وصلت المعرفة لأهلها»| deliv[/guarantor/cases/:id/delivery/]
    guar -->|«اكتب تقرير الأثر»| outc[/guarantor/cases/:id/outcome/]
    outc -->|«أتممنا الحالة»| ceremony
  end
```

`hideTabs` screens: `/cases/new`, `/cases/:id/edit`, delivery and outcome reports, committee story. Full-screen
without the shell: splash, auth screens, `/onboarding`, `/charter`, `/cases/:id/complete`, wizard success.

## Back targets (back header)

| Screen | Back title | Goes to |
|---|---|---|
| `/cases/:id` | status-dependent (see SCREENS.md §Case detail) | `/cases`, `/cases/network`, `/cases/done` or `/guarantor` |
| `/cases/:id/edit` | «تعديل الحالة» | `/cases/:id` |
| `/cases/new/:step` | «طرح حالة» + «n من 5» | previous step, or back in history from step 1 |
| `/guarantor` | «ضماناتي» | `/me` |
| delivery / outcome | «تقرير التسليم» / «تقرير الأثر» | `/guarantor` |
| committee change | «تعديل على حالة» / «سجل التعديلات» | `/committee` |
| committee story | «قصة الأثر» | `/committee` |

## Deep links / notifications

Each notification carries a `path` (any route above); tapping it marks it read, then navigates there.
Invite links `https://infaaq.ly/join/<token>` and reset links `https://infaaq.ly/reset/<token>` must open the app
(Universal Links — see Q8).
