# Infaq — API contract (as called by the web app)

Base: `https://infaaq.ly/api/v1`, JSON, client = openapi-fetch with `credentials: "include"`.
Derived from every call site in the production bundle (`tools/discovery/bundle/app.js`) plus the
real GET responses recorded read-only on 2026-12-04 (sanitized copies in `tools/discovery/api-samples/`).
Phase 2 builds these as Swift service protocols backed by mocks; `AppConfig.dataSource = .live` will use this table.

## Auth & session

- The access token lives **in memory only**. On launch the client calls `POST /auth/refresh` (httpOnly refresh
  cookie) → `{accessToken}`, then `GET /users/me`. Every request carries `Authorization: Bearer <token>`.
- A 401 on a non-`/auth/*` call triggers one refresh + retry (serialised with a lock); if that fails → signed out.
- `POST /auth/logout` clears the cookie; the client also deletes every `localStorage` draft (`infaq:draft:*`).
- iOS mapping: refresh cookie in `HTTPCookieStorage` (or a token in Keychain if the backend adds one); see Q7.

## Endpoints

✱ = differs from the brief's list. R = read, W = write (never called during discovery).

| # | Method & path | R/W | Body → response (fields the UI reads) | Used by |
|---|---|---|---|---|
| 1 | `POST /auth/login` | W | `{username, password}` → `{accessToken}`; 4xx wrong creds, 429 throttled, 403 paused / "locked" | /login |
| 2 | `POST /auth/refresh` | W | cookie → `{accessToken}` | boot, 401 retry |
| 3 | `POST /auth/logout` | W | — | /me «تسجيل الخروج» |
| 4 | `GET /invites/{token}` | R | → `{inviterFullName?, inviterUsername, charterVersion, charterMonth, expiresAt}`; error body `{state: USED\|REVOKED\|EXPIRED, inviterFullName?…}`; 404 unknown | /join, /register |
| 5 | `GET /invites/{token}/username-available?username=` | R | → `{available}` (debounced 400 ms) | /register #1 |
| 6 | `POST /auth/register/{token}` | W | `{username, password, fullNameAr, phone, address}` → `{accessToken}`; 409 taken; 401 invite used/expired | /register #3 |
| 7 | `GET /auth/password-reset/{token}` | R | → `{name?, username}`; error = invalid | /reset |
| 8 | `POST /auth/password-reset/{token}` | W | `{password}`; 429 throttled | /reset |
| 9 | `GET /users/me` | R | `{id, username, fullNameAr?, roles[], profileComplete, needsCharterAcceptance, charterVersion, charterMonth, charterAcceptedAt?, createdAt}` | everywhere |
| 10 | `PUT /users/me/profile` | W | `{fullNameAr, phone, address}` | /complete-profile |
| 11 | `POST /users/me/charter-acceptance` | W | `{charterVersion}` | /register #2, /charter |
| 12 | `GET /users/me/bank-account` | R | `{details: {bankName, accountHolder, accountNumber, iban?} \| null, banks: string[]}` | /guarantor |
| 13 | ✱ `PATCH /users/me/bank-account` | W | `{bankName, accountHolder, accountNumber, iban\|null}`; 400 bad IBAN | /guarantor (brief: PUT) |
| 14 | `GET /circle` | R | `{membersCount, gaveThisMonth, month "YYYY-MM", endsOn "YYYY-MM-DD", daysLeft}` (cached 60 s) | /home, shell |
| 15 | `GET /cases` | R | list: `{id, status, track, category, summary, familySize, targetAmount?, guarantorUsername, guarantorFullName?, guarantorId?, isEmergency, emergencyRequested, createdAt, updatedAt…}` | /home, /me, /guarantor, /committee |
| 16 | `GET /cases/focus` | R | focus case or null; `isCurrentlyFocus` false ⇒ "next, unpublished" | /home |
| 17 | `GET /cases/queue` | R | ordered APPROVED cases | /home |
| 18 | `GET /cases/board` | R | `{focus[], emergencyReviews[], waiting[], network[], completed[], completedThisYear, averageMonths?, awaitingReview}` | /cases tabs |
| 19 | `GET /cases/awaiting-delivery` | R | `[{case, viewerIsGuarantor}]` | /home |
| 20 | `GET /cases/submission` | R | `{canSubmit, activeCases, limit}` | /cases/new |
| 21 | `POST /cases` | W | `{track, category, summary, targetAmount?, familySize, emergencyRequested, criticalDate?, conflictOfInterest, conflictOfInterestNote, beneficiary{fullName, phone, address, situation}, evidence[{description, providedByBeneficiaryConsent:true}]}` | /cases/new «الأمانة» |
| 22 | `GET /cases/{id}` | R | detail: + `body, queuePosition?, effectiveScore?, approvedAt?, closedAt?, monthsActive?, contributorsCount, membersCount, fundingProgress{confirmedAmount, targetAmount, percentFunded}, deliveryDueAt?, deliveryReferenceCode?, outcomeStory?, rejectionReason?, guarantorPhone?, guarantorBank?, viewerHasPendingEdit…`; committee view adds `beneficiary{…}, version, scoredAt, deliveryReport{notes, deliveredOn, receiptNumber}, conflictOfInterest(+Note), criticalDate` | /cases/:id, /committee/cases/:id |
| 23 | ✱ `GET /cases/{id}/content` | R | `{caseId, version, content{…}, pending{id, proposedAt, content}\|null, lastDecision{status, reason, decidedAt}\|null, needsApproval, trackLocked, amountLocked, confirmedAmount}` | /cases/:id/edit |
| 24 | ✱ `PUT /cases/{id}/content` | W | wizard payload + `version`; errors VERSION_CHANGED, TRACK_LOCKED, AMOUNT_LOCKED, AMOUNT_BELOW_CONFIRMED, DATE_PASSED, CASE_REJECTED | /cases/:id/edit |
| 25 | ✱ `DELETE /cases/{id}/content/pending` | W | withdraw pending edit | /cases/:id/edit |
| 26 | `GET /cases/{id}/changes` | R | `[{id, status, changedFields[], before{}, after{}, proposedByName, proposedAt, decidedByName?, decidedAt?, reason?, problem?, viewerCanDecide}]` | committee change |
| 27 | `GET /cases/changes` | R | pending changes `[{id, caseId, category, summary, familySize, proposedByName, proposedAt, changedFields, viewerCanDecide}]` | /committee |
| 28 | `POST /cases/changes/{changeId}/approve` | W | — ; 409 changed meanwhile | committee change |
| 29 | `POST /cases/changes/{changeId}/reject` | W | `{reason}` | committee change |
| 30 | ✱ `PATCH /cases/{id}/status` | W | `{status: FOCUS\|DELIVERING\|APPROVED\|REJECTED, version?, reason?}` | committee case (brief: PUT) |
| 31 | `POST /cases/{id}/score` | W | `{severity, urgency, completability, alternatives, empowerment, version}`; 409 | committee case |
| 32 | ✱ `GET /cases/{id}/emergency` | R | `{isEmergency, promoted, approvalsCount, approvalsNeeded, approvedByUsernames[]}` | committee case |
| 33 | `POST /cases/{id}/emergency/flag` | W | `{reason}` | committee case |
| 34 | `POST /cases/{id}/emergency/approve` | W | `{version}` | committee case |
| 35 | `POST /cases/{id}/demote-focus` | W | — | committee case |
| 36 | `GET /cases/delivery-follow-up` | R | `[{id, summary, guarantorFullName?, guarantorUsername, daysSinceFunded?, isDeliveryOverdue}]` | /committee |
| 37 | ✱ `GET /cases/{id}/offers` | R | `[{id, memberFullName?, memberUsername, memberPhone, offerText, createdAt, status}]` (WITHDRAWN filtered out) | /guarantor |
| 38 | `POST /cases/{id}/offers` | W | `{offerText}`; 409 = already sent (treated as success) | network offer sheet |
| 39 | `GET /cases/{id}/contributions` | R | `[{id, method, amount?, confirmedAmount?, items[], status, viewerCanConfirm, confirmer, contributorFullName?, contributorUsername, createdAt, referenceCode?}]` | /guarantor |
| 40 | `POST /cases/{id}/contributions` | W | BANK/CASH `{method, amount}`; IN_KIND `{method, items[], tayyibatConfirmed:true}` → `{method, amount?, items[], referenceCode?, confirmer}`; 400 = case closed to contributions | contribution sheet |
| 41 | `GET /contributions/me` | R | `[{id, caseId, caseSummary, method, amount?, confirmedAmount?, items[], isConfirmed, confirmer, createdAt, referenceCode?}]` | /home, /me |
| 42 | `GET /contributions/awaiting-confirmation` | R | `[{…, confirmAs: COMMITTEE\|GUARANTOR, contributorName, caseSummary}]` | /committee |
| 43 | `POST /contributions/{id}/confirm` | W | `{}` or `{confirmedAmount}` | /guarantor, /committee |
| 44 | `POST /cases/{id}/delivery-report` | W | `{notes, deliveredOn "YYYY-MM-DD", receiptNumber?}` | delivery report |
| 45 | `POST /cases/{id}/outcome-report` | W | `{notes}` | outcome report |
| 46 | `GET /cases/outcome-stories` | R | `[{caseId, category, summary, familySize, guarantorName, filedAt, viewerCanPublish}]` | /committee |
| 47 | `GET /cases/{id}/outcome-story` | R | `{caseId, category, summary, familySize, notes, guarantorName, filedAt, publishedStory?, viewerCanPublish}` | committee story |
| 48 | ✱ `PUT /cases/{id}/outcome-story` | W | `{story}`; 403 = own case | committee story (brief: POST) |
| 49 | `GET /cycles` | R | list of months `"YYYY-MM"` | /ledger |
| 50 | `GET /cycles/{month}/ledger` | R | `{isOpen, summary{month, confirmedTotal, disbursedTotal, rolledOverTotal}, entries[{kind CONTRIBUTION\|DISBURSEMENT, method?, date, caseSummary, state AWAITING_GUARANTOR\|DOCUMENTED\|…, referenceCode?}], audit{matched, mismatched}}` | /ledger |
| 51 | `GET /notifications/me` | R | `[{id, title, body, path?, readAt?, createdAt}]` | /notifications |
| 52 | `GET /notifications/me/unread-count` | R | `{count}` (every 60 s, on focus, on `infaq:notifications-changed`) | shell bell, /me |
| 53 | `POST /notifications/{id}/read` | W | — | /notifications |
| 54 | `POST /notifications/me/read-all` | W | — | /notifications |
| 55 | ✱ `GET /notifications/push-public-key` | R | VAPID key — **web only**; iOS needs an APNs token endpoint instead (Q6) | push |
| 56 | ✱ `POST /notifications/push-subscriptions` | W | `{endpoint, p256dh, auth}` — web only | push |
| 57 | ✱ `POST /notifications/push-subscriptions/unsubscribe` | W | `{endpoint}` — web only | push |
| 58 | `GET /invites` | R | `[{id, state ACTIVE\|USED\|REVOKED\|EXPIRED, createdAt, expiresAt, usedByName?}]` | /admin |
| 59 | `POST /invites` | W | → `{token, expiresAt}` (shown once) | /admin |
| 60 | `DELETE /invites/{id}` | W | — | /admin |
| 61 | `GET /users` | R | `[{id, username, fullNameAr?, phone?, address?, roles[], status ACTIVE\|PAUSED\|LEFT, createdAt, profileComplete, charterAcceptedAt?}]` | /admin |
| 62 | `PATCH /users/{id}/roles` | W | `{roles: ["MEMBER", …]}`; codes COMMITTEE_FULL, COMMITTEE_MINIMUM, LAST_ADMIN, AUDITOR_EXCLUSIVE | /admin |
| 63 | `PATCH /users/{id}/status` | W | `{status}`; USER_NOT_ACTIVE, CANNOT_DEACTIVATE_SELF | /admin |
| 64 | `POST /users/{id}/password-reset` | W | → `{token, expiresAt}` | /admin |

**Not in the bundle although the brief lists them:** `GET/POST /cases/{id}/changes` as the guarantor's edit
path (the guarantor uses `/content`; `/changes` is committee read-only), any upload endpoint (evidence is text only).

## Enumerations

- Case `status`: SUBMITTED, UNDER_REVIEW, APPROVED, FOCUS, DELIVERING, RESOLVED, CLOSED, REJECTED.
- `track`: FINANCIAL, IN_KIND_NEEDS, NETWORK.
- `category`: MEDICAL, DEBT_PRISON_RISK, POOR_FAMILY, NO_INCOME, JOB_SEEKING, MENTAL_HEALTH, OTHER.
- Contribution `method`: BANK_TRANSFER, CASH, IN_KIND. `confirmer`: COMMITTEE | GUARANTOR.
- Roles: MEMBER, COMMITTEE, AUDITOR, ADMIN. User status: ACTIVE, PAUSED, LEFT.
- Change status: PENDING, APPROVED, REJECTED, WITHDRAWN, APPLIED.

## Error shape

Errors with a `code` (admin, content edits) are mapped to fixed Arabic messages (see SCREENS.md); otherwise the
UI shows a generic per-screen message, and a separate message when `navigator.onLine` is false.
