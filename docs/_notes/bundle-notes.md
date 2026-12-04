# Bundle reading notes (app.js = beautified slice of index-C5maNNz6.js, line refs into tools/discovery/bundle/app.js)

## Infra
- API client: openapi-fetch, baseUrl "", credentials include. Access token in memory; refresh via POST /api/v1/auth/refresh (httpOnly cookie) → {accessToken}. Logout POST /api/v1/auth/logout. 401 → one refresh+retry (not for /auth/*). navigator.locks "infaq:auth".
- Session provider Or: on boot refresh → GET users/me. logout clears drafts (localStorage "infaq:draft:*").
- Drafts: localStorage key "infaq:draft:<key>" = {values, savedAt}.
- Theme: localStorage "infaq:theme" = light|dark; absent ⇒ system. Sets html[data-theme]. theme-color meta: light #F6EFE3, dark #161715 (manifest theme_color #22432F).
- Landing Ar(): profileComplete ? (needsCharterAcceptance ? /charter : /home) : /complete-profile. Guard xd: loading→splash ti; no user→"/"; if Ar(u)!=="/home" redirect to Ar(u). Sd (committee): roles COMMITTEE|ADMIN else /home. "/" (Cd) → Ar(user) or /login. Routes: /cases/:id/guarantor-tools → redirect (Bt). "*" → redirect.

## Components (line)
- Mr 589 Ayah panel: figure bg ayah-bg, border-y-2 gold, px22 pt22 pb16, gap10; blockquote font-quran leading 2.05 text-ink center size 16/17(default)/18; figcaption body 13 faint tabular.
- Pr 631 Logo symbol SVG viewBox "140 36 232 428", width=round(h*232/428). Grain path d="M0 -58 C30 -38 30 38 0 58 C-30 38 -30 -38 0 -58 Z". Stem rect x246 y140 w20 h316 rx10 fill body. Tip <use> fill gold translate(256 102). 6 grains Nr: (198,200,-40),(314,200,40),(192,290,-40),(320,290,40),(192,380,-40),(320,380,40). variant themed→var(--logo-body), reversed→var(--spine-ink).
- Fr 669 Logo inline: symbol + "إنفاق" font-wordmark bold leading-tight gap10.
- Xr 779 Big lockup (splash/panel): sizes splashLaptop{170,105px,25px} splashPhone{128,79px,19px} panel{110,68px,16px}; symbol reversed; "إنفاق" wordmark bold leading1.15 text-ink; "INFAQ" ltr wordmark medium tracking .35em text-spine-muted; gap14 / gap4.
- Zr 803 Phone auth header: Fr h30 wordmark 22px text-emph; px24 pt max(safe,8) pb4; optional trailing `end`.
- Qr 819 Auth layout: phone = Zr header + main px24 pt16 pb max(safe,32); content column gap22. Desktop aside 600px surface-green with Xr panel + tagline «بذرة واحدة، مكان واحد.» (display medium 26/1.6) OR ayah Lr(18) + «دائرة خاصة للعائلة والأصدقاء — بالدعوة فقط.» (15/1.9 muted).
- Ir 686 Stepper: ol flex gap8; each li flex-1 col gap8: bar h3 rounded-sm (done/current bg-accent else bg-edge/45); label 13 tabular "n · label" current semibold accent else medium faint; when >4 labels non-current labels hidden on narrow (<345px container) → only number.
- $r 860 join stepper label «خطوات الانضمام» labels [حسابك, الميثاق, التعريف].
- ei 870 dots pager: aria «الشاشة n من t»; active w26 h8 bg-accent radius4; others w8 bg-edge opacity .5; gap6; 200ms.
- ti 887 Splash: surface-green full screen, Xr splashPhone, 3 dots (w8 h8 bg-ink, opacity .9/.5/.25, splash-dot anim delays 1000/1180/1360ms) mt24 gap28 pb80. aria «إنفاق — جارٍ التحميل».
- Buttons R 962: base rounded-button semibold body, gap10, active:scale .97 (NOT .98), 120ms. Variants: give px28 16px gold/on-gold press gold-press, size xl (min-h 56); primary px28 16px solid/on-solid press solid-press, lg (52); secondary px20 15px border1.5 accent text-accent, md (48); tertiary px20 15px text-accent; text min-w44 px8 15 accent underline decoration-edge offset6; emergency px20 15 border1.5 clay text clay-ink. Disabled: bg disabled-bg, text disabled-ink, inset 1px disabled-rule. Loading: 3 dots 7px (color per variant: on-gold/on-solid/accent/clay-ink) pulse delays 0/160/320ms, sr «جارٍ الحفظ». si = link-button (opens _blank).
- li 1022 Inline notice/alert: rounded-row px16 py12 gap12 14/1.7; error = clay-wash bg, clay-ink text, inset 1px clay; offline/waiting = bg-panel text-ink. Icons 19px: error (refresh arrow), offline (wifi-off), waiting (clock).
- fi 1050 first name: first token, or two tokens if first ∈ {عبد,أبو,ابو,أم,ام} or second ∈ {الدين,الله,الإسلام,الاسلام}.
- Text field z 1343: label semibold 15 ink; box rounded-field min-h52 ps16 pe6 gap10 bg-field border edge; focus border accent + inset 1px accent; error border clay + inset 1px clay; input h50 16px placeholder faint; suffix 14 faint pe10; trailing slot; error 13/1.4 clay-ink role alert; helper 13/1.4 faint.
- Select Si 1387 (chevron 18 at end-14 top-16, muted). Textarea Ci 1433 min-h110 px16 py12 16/1.85.
- Eye toggle xi 1327 44×44 muted; icon bi eye path + slash when shown. aria «أخفِ كلمة السرّ»/«أظهر كلمة السرّ».
- Profile fields wi 1466: «الاسم الكامل» ph «الاسم الثلاثي بالعربية»; «رقم الواتساب» tel ltr right-aligned helper «مع رمز الدولة — الرقم الذي يصلك عليه الواتساب.»; «عنوان السكن» ph «الحي، المدينة»; note 13/1.7 faint «إن ضمنتَ حالة، يرى الأعضاء اسمك ورقم واتسابك للتواصل معك. عنوانك لا تراه إلا اللجنة والإدارة. رقمك وعنوانك محفوظان مشفّرين.»
- Categories Ti: MEDICAL علاج, DEBT_PRISON_RISK دين, POOR_FAMILY أسرة محتاجة, NO_INCOME بلا دخل, JOB_SEEKING بحث عن عمل, MENTAL_HEALTH صحة نفسية, OTHER أخرى.
- Amount Ei: round, toLocaleString en-US (Western digits with commas).
- Month Oi("YYYY-MM") → "<monthName> YYYY".
- Ayahs Lr..Jr (line 713-760) — exact text in bundle: Lr البقرة 261, Rr البقرة 271, zr البقرة 273, Br البقرة 262, Vr البقرة 267, Hr النساء 58, Ur الشورى 38, Wr البلد 17, Gr الإسراء 26, Kr البقرة 274, qr سبأ 39, Jr البلد 11–16.

## /join/:token (yi 1184)
- GET invites/{token} → valid {inviterFullName|inviterUsername, charterVersion, charterMonth, expiresAt}; error body {state: USED|REVOKED|EXPIRED.., inviterFullName...}; 404 → unknown; else failed.
- loading skeleton: h44 w224 pill; h48 w80% row; h96 row (bg-panel).
- failed: alert «ما قدرنا نفتح الدعوة — جرّب مرة ثانية.» + primary xl «جرّب مرة ثانية».
- invalid states (vi): icon hi (72 circle bg-panel, broken-link icon 30), h1 display semibold 28/1.35 emph, p 16/1.95 muted; actions.
  - expired: «انتهت مدّة هذه الدعوة» / «الدعوات تعمل سبعة أيام فقط، حفاظًا على الدائرة. اطلب من ${first} رابطًا جديدًا — يصلك في دقيقة.» / WA link «اطلب دعوة جديدة عبر واتساب» (https://wa.me/?text=enc(«السلام عليكم، انتهت مدّة دعوتي إلى دائرة إنفاق — هل ترسل لي رابطًا جديدًا؟»)) styled secondary 52h px28 16px.
  - used: «استُخدمت هذه الدعوة من قبل» / «كل دعوة تفتح الباب لشخص واحد. إن كان لك حساب، ادخل به. وإن لم يكن، اطلب من ${first} دعوة باسمك.» / primary lg «لديّ حساب — ادخل» → /login
  - revoked|unknown: «هذه الدعوة لم تعد صالحة» / «اطلب من مشرف الدائرة رابطًا جديدًا.» / WA link.
- valid: row avatar 44 circle chip/chip-ink display semibold 18 initial + name 15 semibold + «مشرف الدائرة · أرسل لك هذه الدعوة» 13 faint; h1 display semibold 32/1.35 emph «دعاك {first} إلى دائرة إنفاق»; p 16/1.95 muted «دائرة خاصة للعائلة والأصدقاء: نوحّد إنفاقنا الشهري في حالة واحدة تكتمل قبل أن تُفتح غيرها، ويوصلها ضامن يعرف أهلها — بستر وكرامة.»; 3 promises (gold grain icon 14×22 + title 16 semibold + body 14 muted): حالة واحدة في كل مرة/تكتمل قبل أن تُفتح غيرها. · ضامن يعرف أهلها/يستلم ويوصل ويوثّق بيده. · ستر كامل/لا أسماء ولا مبالغ تُعلن — أبدًا.; Ayah Lr (phone only); primary xl full «انضم إلى الدائرة» → /register/:token; caption 13/1.7 faint «الانضمام بدعوة فقط — هذا الرابط يعمل مرة واحدة، وينتهي بعد 7 أيام.»

## Formatting helpers (1525–1578)
- ki(date) → "d <month>" ; ji(n) → «الشهر <ordinal masc>» (الأول…الثاني عشر) ; B(n) → fem ordinal الأولى…العاشرة else «رقم n».
- Charter V (7 pledges, ordinal + text + ayah): أولًا «أن يكون عطائي لوجه الله، لا لثناءٍ ولا لذكر.» (Rr البقرة 271) · ثانيًا «أن أستر ما أعلم من أحوال الناس، فلا أُفشي حالةً ولا اسمًا ولا مبلغًا.» (zr 273) · ثالثًا «ألّا أُتبع ما أنفقتُ منًّا ولا أذى، وألّا أسأل «من أخذ؟».» (Br 262) · رابعًا «أن أعطي من الطيّبات التي أرضاها لنفسي وأهلي.» (Vr 267) · خامسًا «إن ضمنتُ حالةً، أن أحمل الأمانة كاملة: أستلم وأوصل وأوثّق في وقتها.» (Hr النساء 58) · سادسًا «أن أقبل قرارات اللجنة وترتيب الطابور بصدرٍ رحب.» (Ur الشورى 38) · سابعًا «أن أذكّر إخوتي بالخير برفق، بلا استعجالٍ ولا ضغط.» (Wr البلد 17)
- Ni: «النسخة ${version} · ${Oi(month)} · سبعة عهود، لكل عهد آية»
- Pledge list Pi: gap26; li gap14; p 17/1.9 ink: ordinal span display semibold 20 emph me6, then "— " + text; then Ayah (17).

## Hold-to-sign Ri (1664)
- durationMs 1250. states ready/holding/done; locked.
- locked: disabled, min-h60 radius14 border disabled-rule bg disabled-bg text disabled-ink semibold 16, lock icon Ii + «أكمل القراءة حتى النهاية أولًا».
- ready/holding: border-2 accent bg-paper text-ink, active scale .98; fill span bg-hold-fill origin-right scaleX 0→1 linear over 1250ms; release before end → back to 0 over 200ms cubic-bezier(0.23,1,0.32,1). Icon Fi (pen/key) + «اضغط مطوّلًا لتوقّع» / «واصل الضغط…». aria «اضغط مطوّلًا لتوقيع الميثاق».
- done: bg-solid on-solid, check icon Li (stroke 2.4) + «وقّعتَ الميثاق», fade-in. vibrate(12) unless reduced motion → iOS haptic.

## Charter screen Hi (1746) — shared by /register step 2 and /charter
- Read progress: IntersectionObserver; pledge counted read when its bottom enters viewport (phone rootMargin bottom -130px). locked until all 7 read.
- Phone: Zr header; main px24 pt16 gap22: [steps slot] ; h1 «الميثاق» display semibold 30/1.35 emph + Ni() 14 faint tabular (gap8); p 17/1.95 muted «أتعهد بصفتي عضوًا في دائرة إنفاق:»; pledges; sticky bottom bar bg-bg -mx24 px24 pt14 pb max(safe,10) gap8 centered: [error], hold button, 13/1.7 faint «قرأت n من 7 · ثانية وربع من الضغط».
- Desktop aside: «قرأت» card, «n من 7», progress bar, «يُفتح التوقيع حين تصل إلى آخر عهد. الضغط المطوّل ثانية وربع — حتى يكون قرارًا لا لمسة عابرة.», «ترجع للميثاق متى شئت من «دائرتي».»

## Validation (1845–1885)
- fullNameAr: trim, collapse spaces; /^[ء-غـ-ْٰٱ ]{3,80}$/ else «اكتب اسمك الكامل بالحروف العربية.»
- phone normalize Gi: strip spaces - ( ) . ; leading 00 → +. /^\+[1-9]\d{7,14}$/ else «اكتب رقم الواتساب كاملًا مع رمز الدولة — يبدأ بـ ‎+218 للأرقام الليبية.» (contains U+200E before +218). Default value «+218 ».
- address trim length 5..300 else «اكتب عنوانك: الحي والمدينة على الأقل.»
- username /^[a-zA-Z0-9_]{3,32}$/, maxLength 32, trimmed on input; error «ثلاثة أحرف أو أكثر: أحرف إنجليزية أو أرقام أو (_) فقط» (shown live if invalid chars, or after submit if invalid). Taken: «هذا الاسم مأخوذ — جرّب «⁦{u[0..30]}_a⁩» أو «⁦{u[0..31]}2⁩».» (U+2066/U+2069 isolates). Availability check debounced 400ms GET invites/{token}/username-available?username= → {available}.
- password ≥10. Strength Xi: <10 → 1 bar «عشرة أحرف على الأقل»; len≥14 && ≥3 classes → 4 «كلمة سرّ قوية»; has digit → 3 «كلمة سرّ جيدة»; else 3 «كلمة سرّ جيدة — أضف رقمًا لتصير أقوى.». Meter: 4 bars h4 gap4 rounded-sm accent/panel; label 13 muted. Shown when password non-empty and no length error.

## /register/:token (Qi 1887) — steps via URL hash #1/#2/#3
- invite loading → Qr empty; invite not valid → redirect /join/:token.
- Step 1: $r(1); h1 «أهلًا بك في الدائرة» (30); p 16/1.95 muted «حساب بسيط يحفظ مساهماتك لك وحدك.»; fields gap18: «اسمك كما يعرفك أهل الدائرة» ph «آدم عبدالله» helper «يراه المشرف واللجنة، ولا يظهر لبقية الأعضاء إلا إن ضمنتَ حالة.»; «اسم المستخدم» ph adam ltr right-aligned helper «تدخل به فقط. لا بريد ولا رقم هاتف.»; «كلمة السرّ» + eye + meter (error «عشرة أحرف على الأقل»). Primary xl «التالي: الميثاق»; caption «بالدخول تقبل أن الدائرة خاصة، وأن ما تراه فيها أمانة.» Submit: re-check availability → #2.
- Step 2: Hi charter with $r(2); on signed wait 900ms → #3.
- Step 3: $r(3); h1 «أكمل بياناتك»; [error alert]; wi fields (hideName) ; primary xl «أنشئ حسابك». POST auth/register/{token} {username,password,fullNameAr,phone,address} → {accessToken}; 409 → username taken, back to #1; 401 «رابط الدعوة انتهت صلاحيته أو استُخدم — اطلب رابطًا جديدًا من الإدارة.»; else «ما قدرنا ننشئ حسابك — راجع البيانات وجرّب مرة ثانية.». Then POST users/me/charter-acceptance {charterVersion}, refresh user, → /onboarding.

## /login (ra 2117)
- Qr panel tagline. h1 «أهلًا بعودتك» display semibold 32/1.35 emph; p «الدفتر كما تركته.» 16/1.95 muted; [error alert li]; form gap22: fields gap18 (username ph adam ltr text-right; password + eye); primary xl full «ادخل». Footer gap4 pt4: «نسيت كلمة السرّ؟» 14 semibold; «اطلب من مشرف الدائرة رابط إعادة التعيين — لا نستعمل البريد ولا الرسائل.» 13/1.7 faint.
- Errors: empty fields or 4xx → «اسم المستخدم أو كلمة السرّ غير صحيحة — جرّب مرة ثانية.»; 429 «محاولات كثيرة متتالية — انتظر دقيقة ثم جرّب مرة ثانية.»; 403 w/ message containing "locked" «محاولات كثيرة متتالية — انتظر ربع ساعة ثم جرّب مرة ثانية.»; other 403 «هذا الحساب موقوف حاليًا — تواصل مع مشرف الدائرة.». Error clears on typing. Success → GET users/me → Ar().

## CSS tokens (verified = brief §3.1 exact). Extras:
- Fonts: Thmanyah Sans files Regular(300–450) Medium(451–650) Bold(651–900); Serif Display Medium(300–650) Bold(651–900). Alexandria only 700 file (INFAQ line uses font-medium → browser uses 700 file/synth). fonts.css header: "Since 2026-12-03 Thmanyah (licensed) is the display/UI face"; Markazi/Noto/Amiri/Alexandria are OFL.
- --fd display, --fu body, --fn figures (Noto Sans Arabic), --fq Quran Amiri, --fw wordmark Alexandria.
- prefers-contrast:more → faint=muted, rule=edge, grain-empty=edge.
- .surface-green (splash, auth side panel, completion): bg #22432F (completion variant #1C2A21); ink #F6EFE3, muted #D3DDD5, faint #B5C4B9, emph/accent/solid #F6EFE3, on-solid #1C2A21, stem #F6EFE3, grain-empty #F6EFE3@35%, seal #F6EFE3@7%, seal-ring @18%, ayah-bg @6%, edge @50%, rule @14%, logo-body #F6EFE3.
- spine-w 272, aside-w 340, phone-w 390.

## Sunbula (progress ear) sa (2235) — NOT the logo geometry
- svg viewBox 0 0 200 210, height = round(width*1.05). Stem rect x97 y45 w6 h142 rx3 fill var(--stem).
- grain path oa "M0 -23 C12 -15 12 15 0 23 C-12 15 -12 -15 0 -23 Z"; 7 grains ia [x,y,rot]: (125,148,40),(75,148,-40),(125,113,40),(75,113,-40),(123,78,40),(77,78,-40),(100,40,0) — fill order bottom-right first, top last.
- per grain fraction l = clamp(filled - i, 0..1). Empty: outline stroke grain-empty 2. Partial: gold fill clipped from bottom (rect x-14 y=23-46l w28 h46l). Full: gold fill (outline fades out "ear-outline-out").
- pale mode: next grain (index ceil(filled)) shows gold fill 28% + gold stroke 70% "growing" (animate-grain-fill delay 150ms).
- grow: each filled grain animate-grain-fill delay 150+i*120ms; revealDelayMs: fade-in at delay.
- label → role img aria-label.
- Seal ca: circle bg-seal size S, inner ring inset 4.5% border seal-ring 1px; ear width round(S*.66), marginTop S*.03.
- Mini row la: 120×22, 7 ellipses rx5.5 ry9 at cx=112-16i (RTL, first at right), stroke grain-empty 1.6, gold fill clipped from bottom.
- Progress fill = percentFunded/100*7 (os). Label ss: «${n} من 7 حبّات» n integer or toFixed(1).

## /onboarding va (2573) — 4 screens, swipeable (threshold 80px or velocity .5; rubber-band .2 at ends), animate-page-next/prev
- phone: Zr header; main px24 pt16 gap22; dots pager ei (4); content; footer px24 pt44 pb max(safe,32) gap12: primary xl «التالي» (last: «ابدأ»), text button «تخطَّ» (hidden on last). Skip/finish → /home (replace).
- h1 ga: display semibold 30 (small:28) leading 1.35 emph.
- 1: Seal ca filled 0 size 220 centered; h1 «الغاية: العمل الصالح»; p 17/1.95 muted «لسنا جمعية ولا منصة تبرّعات — نحن عادة عائلية أُعطيت نظامًا. لا نقيس إلا شيئًا واحدًا: حالات اكتملت.»
- 2: h1(small) «قواعدنا الثلاث — من كتاب الله»; ol gap24; each: row baseline gap10 [number figure 15 faint][title display semibold 22 emph]; desc 15 muted; Ayah size16. Items: «نركّز، فلا نبعثر»/«حالة واحدة تكتمل قبل غيرها.»/الإسراء 26 · «نعطي من الطيّبات»/«لا نعطي إلا ما نرضاه لأنفسنا.»/البقرة 267 · «نستر، فلا نمنّ ولا نُحرج»/«العطاء مستور، والكرامة فوق كل شيء.»/البقرة 262.
- 3: h1 «رحلة الحالة»; p 16/1.95 muted «من أول كلمة يقولها الضامن، إلى آخر حبّة في السنبلة.»; ol gap16 rows gap16: Sunbula w40 (filled 0,0,2,5,7; reveal 240+i*150ms) + title 16 semibold + desc 14 muted: «ضامن يعرف أهلها يطرحها»/«واحد منا يحمل أمانتها من أولها لآخرها.» · «اللجنة تراجع بسرّية»/«تفاصيل أهلها لا يراها إلا اللجنة.» · «تصبح حالة التركيز»/«حالة واحدة تملك الشاشة.» · «جمعنا يملأ السنبلة حبّةً حبّة»/«كل مساهمة حبّة، حتى تكتمل السبع.» · «يوصلها الضامن ويوثّق»/«ثم نفتح غيرها.»
- 4: h1 «آداب الدائرة»; p «أربع عادات صغيرة تحفظ ما بيننا.»; ul gap18 rows gap14: icon tile 44 rounded-button bg-chip text-accent icon 21 + title 16 semibold + desc 14 muted: lock «ما تراه هنا أمانة»/«لا لقطات شاشة تُشارك، ولا أسماء تُذكر خارج الدائرة.» · phone «الضامن هو طريقك»/«لترتيب التسليم تواصل معه وحده — لا مع أهل الحالة.» · eye-off «إن عرفتَ أهل حالة، استرهم»/«لا تسأل، ولا تلمّح. الستر جزء من العطاء.» · bell «نذكّر ولا نُلحّ»/«تذكير واحد هادئ كل شهر. لا شيء أكثر.»
- NOTE: brief's "add-to-home and notification prompts" are NOT in onboarding flow (see reminder prompt ~3061+).

## /charter ya (2695): Hi without steps; POST users/me/charter-acceptance {charterVersion: user.charterVersion}; error «ما قدرنا نسجّل قبولك للميثاق — جرّب مرة ثانية.» (resets hold button); success → after 900ms refreshUser → guard moves to /home. User has charterVersion, charterMonth.

## Icons (Ma base 24 viewBox stroke 1.8 round): Na plus, Pa close(x), Fa check, Ia lock, La copy, Ra phone, za calendar, Ba refresh, Va chevron (M9 5l7 7-7 7 — directional), Ha bell, Ua share/network, Wa briefcase, Ga stethoscope. Others inline: eye, eye-off, wifi-off, clock, broken-link, key/pen (Fi).

## Sheet/Dialog Xa (2960)
- Portal, scrim bg-scrim fade-in (tap closes unless disableDismiss).
- Sheet (phone): bottom, bg-raised, rounded-t-sheet(26), max-h 88dvh, scroll; px24 pb max(safe,32) gap20; grabber sticky top pt12 pb10 bar 44×5 bg-edge/60; animate-sheet-up. Drag-to-dismiss from grabber or when scrollTop 0 & not on control: >120px or velocity >.5 → close (220ms cubic-bezier(.32,.72,0,1)); upward rubber-band -sqrt(-dy)*2. Escape closes; focus trap.
- Dialog: centered px16, max-w 460, rounded-dialog(22) shadow-lift, px24 py26 gap14, animate-modal-in, no grabber, no drag.
- wide variant for desktop 880.

## Push / install prompts (U 3300) — mounted in app shell; triggered by window event "infaq:reminder-prompt" (so())
- skip if localStorage "infaq:push-ask-dismissed"="true". iOS Safari not standalone → install sheet uo; else if push status "off" → dialog H.
- Install sheet uo («ثبّت إنفاق على شاشتك»/«يفتح كتطبيق، وتصلك التذكيرات.»; steps «اضغط زرّ المشاركة»/«أسفل المتصفح في سفاري», «اختر «إضافة إلى الشاشة الرئيسية»»/«ستجد السنبلة بين تطبيقاتك»; «فهمت», «لاحقًا») → iOS: DROP.
- Reminder dialog H: icon tile 52 rounded-row bg-chip accent bell 24; h2 display semibold 24 emph «نذكّرك حين تُفتح الدورة؟»; p 15/1.95 muted «تذكير واحد هادئ في بداية كل شهر، ثم تنبيه حين يؤكّد الضامن مساهمتك. لا استعجال ولا إلحاح.»; error 14 clay-ink «ما قدرنا نفعّل التنبيهات — جرّب مرة ثانية من صفحة التنبيهات.»; primary lg full «نعم، ذكّرني» (loading); text «لاحقًا». Any close → dismissed flag. iOS: «نعم، ذكّرني» → UNUserNotificationCenter.requestAuthorization + register APNs.
- Push endpoints (web; replace by APNs later): GET notifications/push-public-key, POST notifications/push-subscriptions {endpoint,p256dh,auth}, POST notifications/push-subscriptions/unsubscribe {endpoint}. Status: unsupported/denied/on/off.

## Nav icons (fo 21px stroke 1.8, stroke color via className): po home (house), mo cases (two stacked rects), ho ledger (receipt), go committee (shield), _o me (person), zo guarantees (bookmark+check). Bo theme: dark → sun icon (19) [shows sun when currently dark], else moon.
- Unread count yo: GET notifications/me/unread-count {count} every 60s + on focus + on event "infaq:notifications-changed".
- Circle Po: GET circle cached 60s.
- isGuarantor Ro/Lo: GET cases → any item has guarantorUsername === me.username. (decides "ضماناتي" nav visibility, presumably)

## Plurals W(n, forms) using Intl.PluralRules('ar'): one→forms.one (no number), two→forms.two (no number), few/many/other → "${n en-US} ${form}". (zero→other!)
- عضو: one «عضو واحد», two «عضوان», few «أعضاء», many «عضوًا», other «عضو»; accusative variant wo two «عضوين».
- حركة: «حركة واحدة»,«حركتان»,«حركات»,«حركة»,«حركة».
- يوم To: «يوم واحد»,«يومان»,«أيام»,«يومًا»,«يوم».
- شهر: «شهر واحد»,«شهران»,«أشهر»,«شهرًا»,«شهر».
- مساهمة: «مساهمة واحدة»,«مساهمتان»,«مساهمات»,«مساهمة»,«مساهمة».
- أسبوع: «أسبوع واحد»,«أسبوعان»,«أسابيع»,«أسبوعًا»,«أسبوع».
- حالة: «حالة واحدة»,«حالتان»,«حالات»,«حالة»,«حالة».
- عرض: «عرض واحد»,«عرضان»,«عروض»,«عرضًا»,«عرض».
- (فرد defined later?)

## App shell Xo (3699) — PHONE LAYOUT
- Role labels Vo: MEMBER عضو, COMMITTEE لجنة, AUDITOR مدقّق, ADMIN إدارة. Role line = unique labels joined « · », MEMBER prepended if absent.
- Bottom tab bar (phone, unless hideTabs): fixed bottom, bg-paper, border-t rule, px6 pt8 pb max(safe,8). Items v = [home, cases, ledger, (committee if COMMITTEE|ADMIN), me]. Guarantees NOT in tab bar; when active==="guarantees" the "me" tab is highlighted.
  - Tab Yo: flex-1 min-h56 col gap4 13px; active text-accent semibold, inactive text-faint medium; icon pill w56 h30 rounded-chip (active bg-chip), icon 21 stroke-current; label truncate; press scale .96.
- Top header (when no `back`): px20 pt max(safe,6) pb10, space-between: [logo button Fr h30 wordmark 22 emph → /home, aria «الرئيسية»] … [bell button 44×44 rounded-button border rule, bg-paper (bg-chip when on /notifications), text-accent, bell icon 20; unread dot 8×8 bg-accent ring-2 ring-paper at top-8 end-8]. aria «التنبيهات — ${n} غير مقروءة» | «التنبيهات».
- Back header (when `back`): px12 pt max(safe,6) pb4 gap8: back button 44 text-accent chevron Va (points left in LTR path "M9 5l7 7-7 7" = right-pointing chevron; in RTL "back" points right) aria «رجوع»; h1 display semibold 22 emph = back.title; optional note ms-auto pe8 14 faint tabular.
- main: px20 pt4 gap16, pb = 96+safe (tabs) or max(safe,32) (hideTabs); animate-page-in. Optional `header` node then content column gap16 (+ aside "context" column stacked below on phone, gap14).
- Desktop spine (lg): 272 wide bg-spine; brand row (logo 40 reversed + «إنفاق» 26 + «دائرة خاصة · N عضوًا» from GET circle membersCount); main items [home,cases,ledger,me]; section «أدوار خاصة» (lock 14) with [guarantees if guarantor, committee if role]; footer: avatar initial, name, roles, theme toggle 44 (aria «المظهر الفاتح» when dark / «المظهر الداكن»). Spine item Jo: min-h50 px18 gap14 16px; active bg-spine-active spine-ink semibold + 3px bar at start top12 bottom12; inactive spine-muted medium.
- THEME TOGGLE exists only in desktop spine here (check /me for phone).

## Chip G (3876): self-start capsule px12 py7 13px medium leading-none gap6. tones: tint bg-chip/chip-ink; solid bg-solid/on-solid; quiet muted + inset 1px edge; lock clay-ink + inset 1px clay; gold bg-gold/on-gold.
## Empty state Qo: card (bg-paper border rule rounded-card shadow) px24 py44 gap14 centered; icon 64×80 single grain outline (grain-empty 2) + stem line (stem 3); heading display semibold 22/1.4 emph balance; body 15/1.9 muted max-w320; optional secondary button.
## Single grain $o (size 20, h=1.9×): gold fill, pale = 28% fill + 70% stroke.
## Journey ts: 4 steps es [طُرحت, راجعتها اللجنة, نجمع الآن, يوصلها الضامن] aria «رحلة الحالة». Circles 26: done bg-solid + check 14 on-solid; current bg-paper inset 2px accent + 4px chip halo, inner dot 9 accent; future bg-paper inset 1.5 edge. Connector top13 from start calc(50%+17px) width calc(100%-34px) 1.5px: done solid accent, else dashed edge. Labels 13: current semibold accent; done medium muted; future medium faint.
## Contributors dots ns: 14px circles gap7 wrap; filled bg-gold, else inset 1.5 grain-empty. aria «ساهم n من t عضوًا».
## Page header rs: h1 display semibold 26/1.35 emph + optional line 15 muted (gap6); trailing actions.
## Section title is: h2 display semibold 17 emph + note 14 faint tabular (baseline gap12).
## Card class as = bg-paper border rule rounded-card(16) shadow.
## Helpers: os fill = percentFunded/100*7; cs guarantor name = guarantorFullName ?? guarantorUsername; ls remaining = max(0, target - confirmedAmount) or null; us days since.
- ds(days): <1 «اليوم»; <14 W(d,يوم); <60 W(floor(d/7),أسبوع); else W(floor(d/30),شهر).
- fs(days): <1 «اليوم» else «منذ ${W(d, يوم with two «يومين»)}».
- فرد forms ps: one «شخص واحد», two «فردين», few «أفراد», many «فردًا», other «فرد».
- Case title K(case): summary ≤60 chars → title=summary, body null; else familySize 1 → «شخص واحد — ${cat}»; familySize n → «عائلة من ${W(n,ps)} — ${cat}»; else title=cat; body=summary.
- Methods hs: BANK_TRANSFER bank «تحويل مصرفي»; CASH cash «نقدًا»; IN_KIND inkind «عينًا».
- gs privacy note: «يظهر لك وللضامن، وللجنة والمدقّق والإدارة للتحقّق فقط — لا يُعلن في السجل أبدًا.»
- _s(confirmer): COMMITTEE → «تُحتسب حين تؤكّدها اللجنة» else «تُحتسب حين يؤكّدها الضامن».
- vs money: en-US, 0 or 2 decimals. ys parse: Arabic-Indic/Persian digits→western, ٫→., strip non [\d.]. bs valid amount /^\d{1,8}(\.\d{1,2})?$/ and >0.
- xs relative date: ≤0 «اليوم», 1 «أمس», 2 «قبل يومين», ≤10 «قبل n أيام», else ki «d month».
- Ss count-up animation 700ms easeOutCubic (skip reduced motion).
- ws "grain-waiting": localStorage "infaq:grain-waiting" list of my unconfirmed contribution ids; returns true if one became confirmed since last visit (→ celebration).
- Admin error codes Ts: COMMITTEE_FULL «اللجنة مكتملة (5 أعضاء). أزل أحدهم أولًا.» · COMMITTEE_MINIMUM «لا تقلّ اللجنة عن 3 أعضاء. أضف البديل أولًا، ثم أزل هذا العضو.» · LAST_ADMIN «لا بد أن تبقى في الدائرة إدارة واحدة على الأقل.» · AUDITOR_EXCLUSIVE «المدقّق لا يكون في اللجنة ولا في الإدارة.» · USER_NOT_ACTIVE «هذا العضو غير نشط. أعد تفعيله أولًا.» · CANNOT_DEACTIVATE_SELF «لا يمكنك إيقاف حسابك أو إخراجه بنفسك.» · INVITE_USED «استُخدمت هذه الدعوة بالفعل.» · INVITE_REVOKED «أُلغيت هذه الدعوة من قبل.»
- Es(err): Ts[err.code] or «ما قدرنا نحفظ التغيير — جرّب مرة ثانية.»
- Ds user name = fullNameAr ?? username. Os digits only (for wa.me).
- Method icons ks: bank (columns), cash (banknote), inkind (box), report (doc). js icon slot: rounded-button bg-chip text-accent, slot 42/icon 20 default.
- Copy Ms: clipboard, "copied" for 2s.

## Contribution sheet Vs (4469) — Xa wide sheet. Opened from Focus case «ساهم».
- Steps labels Ns [الطريقة, التفاصيل, التأكيد]; current = 3 if submitted, 2 if method chosen, else 1. Stepper aria «الخطوة n من 3».
- Header (px20 pt4 pb20 gap16): row [col gap4: «مساهمتك في حالة التركيز» 13 faint; h2 display semibold 20 ink line-clamp-2 = K(case).title] + close button 44 rounded-button border rule muted X (aria «إغلاق»); then stepper Ir. On confirmation step header row hidden on phone (stepper stays).
- FORM (steps 1–2 in same view):
  - fieldset px20 pb20: legend display semibold 14 emph «كيف ستساهم؟» pb12; row of 3 method cards gap10 (phone: flex-1, column, centered): Ls card rounded-row bg-paper px8 py14 gap8; selected inset 2px accent else inset 1px edge; disabled bg-paper-2 + icon opacity .5 + label faint. icon slot 44/22; label 15 semibold: phone short label (BANK «تحويل», CASH «نقدًا», IN_KIND «عينًا»). (desktop also hint: bank «إلى حساب الضامن» | «لم يضف الضامن حسابه بعد»; cash «يستلمها ${first} يدًا بيد»; inkind «أغراض تحتاجها الأسرة»; radio dot.)
  - if no guarantorBank: phone note 13 faint «التحويل غير متاح: لم يضف الضامن حسابه بعد.» (bank disabled)
  - details column px20 pb20 gap18:
    - none selected: 15/1.9 muted «اختر الطريقة، ثم نكمل التفاصيل. لا مبلغ مقترح ولا حدّ أدنى — أنت أعلم بما تستطيع.»
    - BANK: Is group aria «حساب الضامن»: px18 «حساب الضامن · {bankName}» 13 muted; holder 17 semibold (accountHolder ?? guarantor name); copy rows Fs «رقم الحساب», «الآيبان» (if iban): row bg-panel rounded-row px18 py14 gap14: label 13 muted + value figure tabular medium 19 (big 24) select-all; copy button min-h44 px14 rounded-button border edge bg-paper accent 14 semibold [copy icon «انسخ» | check «نُسخ»].
    - CASH: panel row (bg-panel rounded-row px18 py14): 15/1.8 ink «اتفق مع ${guarantor} على موعد التسليم.» (own case: «المبلغ عندك أصلًا: سجّله ليظهر في السجل.») + WA link button secondary bg-paper [phone icon «تواصل»] → https://wa.me/{digits(guarantorPhone)} (not own case and phone present).
    - BANK|CASH: field «المبلغ» suffix «د.ل» inputMode decimal maxLength 11, value sanitized ys, figure font 20px tabular. Error (after submit attempt): «اكتب المبلغ بالأرقام، مثل 250.»
    - IN_KIND: items editor Rs: label display semibold 14 emph «ماذا ستقدّم؟»; rows field-like (ps16 pe4 min-h52) input maxLength 200 placeholder first «أرز 25 كغ» others «صنف آخر», aria «الصنف n»; delete X 16 faint (when >1) aria «حذف {item}»|«حذف الصنف n»; Enter on last non-empty adds; «أضف صنفًا» (+ icon) accent 15 semibold, max 30 items. Then Ayah Vr (البقرة 267). Then tayyibat checkbox zs: row rounded-row bg-paper px18 py16 gap16, border inset 1.5 gold (checked) / edge; seal 52 circle bg-seal with grain 22×30 (gold fill if checked else grain-empty outline), checked adds 4px paper + 1px gold ring; title display 16 semibold/1.6 ink «أشهد أنها من الطيّبات التي أرضاها لنفسي»; sub 13 faint «شهادتك بينك وبين الله — نحفظها ولا نعرضها.». Errors: «اكتب صنفًا واحدًا على الأقل.» / «بقيت شهادتك أنها من الطيّبات.» (13 clay-ink alert)
    - own case (I'm guarantor) & method chosen: 15/1.8 muted «أنت ضامن هذه الحالة، فيؤكّد مساهمتك عضو آخر من اللجنة.»
    - submit error li: 400 «لم تعد هذه الحالة تستقبل مساهمات الآن. أغلق الورقة وحدّث الصفحة.»; other «ما قدرنا نحفظ مساهمتك — جرّب مرة ثانية.»; offline «لست متصلًا الآن. ما كتبته باقٍ هنا، أعد المحاولة حين يعود الاتصال.»
  - footer px20 pb max(safe,24) gap12 (phone column): give button «سجّل المساهمة» (disabled until method; loading) FIRST; then privacy note Bs centered (lock 15 + «مبلغك|ما تقدّمه» + " " + gs) 13/1.7 faint. («رجوع» text button desktop only.)
  - POST cases/{id}/contributions body IN_KIND {method, items[], tayyibatConfirmed:true} else {method, amount:number}. Response: {method, amount?, items[], referenceCode?, confirmer: "COMMITTEE"|"GUARANTOR"...}
- CONFIRMATION (step 3):
  - stepper (header row hidden on phone). Body px20 pb24 gap20: centered col gap10: Seal ca size 196 filled=focus fill (pale → next grain glowing) + 14 muted centered «حبّتك ${_s(confirmer)}» ; h2 display semibold 28/1.4 emph balance «وصلت مساهمتك، بارك الله فيك» (focused); status list aria «حالة المساهمة» gap4: [24 circle bg-solid check 13] «سجّلتها» 15 semibold / «الآن» 13 faint; connector 2×18 bg-edge/50 ms11; [24 circle inset 1.5 edge w/ 8px dot edge] «بانتظار تأكيد اللجنة|بانتظار تأكيد الضامن» 15 medium muted / COMMITTEE: «أنت ضامن هذه الحالة، فيؤكّدها عضو آخر من اللجنة. يصلك تنبيه حين تُؤكَّد.» else «يصلك تنبيه حين يؤكّدها ${first}» 13 faint; reference Fs big «رقم المرجع — احفظه لنفسك»; Bs note «الصدقة سرّ — لا مشاركة ولا إعلان. مبلغك|ما قدّمته» + gs (14px). Then Ayah Kr (البقرة 274) size 18.
  - footer px20 pb max(safe,24) gap8: primary «تمّ» (min-h56 on phone) ; text «عرض مساهماتي» → /me#contributions. Close/تمّ → onSubmitted() (refresh) and 350ms later fire reminder prompt (so()).

## /home $s (5165) — data Us(): parallel GET cases/focus, cases/queue, cases, cases/awaiting-delivery, contributions/me. focus = focus|null; urgent = cases where isEmergency && status FOCUS && id≠focus; next = first queue item ≠ focus; completed = most recent CLOSED by updatedAt; awaiting = awaiting-delivery [{case, viewerIsGuarantor}]; mine = my contributions (caseId,isConfirmed,confirmer,id). Cached in memory per user; reload on focus/online.
- NOTE: greeting «صباح النور|مساء النور يا {first}» (4:00–11:59 = صباح) + «بذرة واحدة، مكان واحد» + «اطرح حالة» + bell are DESKTOP ONLY. Phone: sr-only h1 «الرئيسية»; standard top header (logo + bell).
- p (shown focus) = focus if focus.isCurrentlyFocus; otherwise focus is a not-yet-published "next" case.
- PHONE ORDER (main column):
  1. offline notice li kind offline: «لست متصلًا الآن.» + (if cached data) « نعرض آخر ما وصلنا.»; error with data: li error «ما قدرنا نحدّث الصفحة — نعرض آخر ما وصلنا.»
  2. awaiting-delivery cards qs (each): card px22 py20 gap16: chips [gold «اكتمل الجمع»][tint category]; row gap20: Sunbula w64 filled 7 (aria «السنبلة مكتملة: 7 من 7 حبّات») + col gap4: h3 display semibold 20/1.45 ink clamp3 = title; p 15/1.8 muted: guarantor «اكتمل الجمع بفضل الله. أوصل الأمانة لأهلها، ثم اكتب تقرير التسليم.» else «اكتمل الجمع بفضل الله. يوصلها الآن ${guarantor} بيده.»; if deliveryDueAt: 13 faint «تأخّر تقرير التسليم عن موعده.» | «يُوثَّق التسليم قبل ${d month}.»; my-grain row Gs; guarantor: primary «اكتب تقرير التسليم» → /guarantor/cases/:id/delivery.
  3. loading (no data, no error): skeleton Zs (hero card rounded-hero p22 gap20: chip 96×28, line 70%×32 r7, circle 208, 160×48 r7, full×56 rounded-button) sr «نحمّل حالة التركيز».
  4. no data + error: empty Qo «لم تصلنا الصفحة» / offline «حين يعود الاتصال نفتحها لك.» | «الخلل عندنا لا عندك. مساهماتك محفوظة كما هي.» / secondary «جرّب مرة ثانية».
  5. focus present: section title «حالة التركيز» note «${ji(monthsActive)} لهذه الحالة» (e.g. «الشهر الثاني لهذه الحالة»); HERO Ks; urgent cards; section «رحلة هذه الحالة» + card (px6 py20) journey current=2.
     - no focus shown: urgent cards; if focus (unpublished next): section «الحالة القادمة» + card px22 py20 gap14: chips [quiet «لم تُنشر بعد"][category]; h3 display semibold 22/1.45 ink; body 16/1.95 muted; 14/1.8 faint «الأولى في الطابور. تفتح المساهمة حين تنشرها اللجنة حالةَ تركيز.»
     - no focus at all: empty Qo heading awaiting>0 ? «لا حالة تركيز مفتوحة الآن» : «لا حالة تركيز بعد»; body «اكتملت الحالة السابقة، وتنشر اللجنة التالية حين تراجعها.» | «الدائرة تتأسس. أول حالة تصل من ضامن يعرف أهلها.»; action «اطرح حالة» → /cases/new.
  6. grid (1 col phone, gap16): completed card (px24 py20 gap8): row [13 faint «آخر ما اكتمل»][gold chip «مكتملة»]; title 16 semibold clamp2; link-button 14 semibold accent underline «لحظة الاكتمال» → /cases/:id/complete. Next card (only when focus shown): row [«التالية في الطابور»][category chip]; title 16 semibold; «المطلوب ${amt} د.ل» 14 muted.
  7. if any focus: text button centered «تعرف حالة محتاجة؟ اطرح حالة» → /cases/new (phone only).
  8. CONTEXT (stacked below on phone): section title «الدائرة هذا الشهر» + card Xs (px22 py22 gap16): p baseline gap10: gaveThisMonth display medium 40/1.1 emph + «من ${W(membersCount, wo)} ساهموا» 15 muted; dots ns if membersCount ≤ 30; 14/1.85 faint «الدائرة تتحرّك معًا — بلا أسماء ولا مبالغ.» + phone-only « ${Ys(daysLeft)}.» where Ys: 0 → «اليوم آخر أيام الدورة», else «بقي ${W(d,يوم)} على إغلاق الدورة». (desktop cycle card: «دورة {month}», chip «مفتوحة», «1 — {endDay} {month}», bar bg-mist, «… — بلا استعجال.»). Then Ayah qr (سبأ 39).
- circle: {membersCount, gaveThisMonth, month "YYYY-MM", endsOn "YYYY-MM-DD", daysLeft}.

## Focus HERO Ks (phone = container <600)
- section bg-paper border rule rounded-hero(20) shadow px22 py22 gap20.
  - chips row gap8: (desktop only «حالة التركيز» solid) ; isEmergency → lock chip «فكّ رقبة»; tint category.
  - h3 display semibold 24/1.45 ink = title.
  - (phone) Seal ca 208 filled f pale(if I have unconfirmed) aria «السنبلة: ${ss}» + 14 muted ss «n من 7 حبّات» centered gap12.
  - remaining: 14 faint «المتبقي لتكتمل»; baseline gap8: number display medium leading1.1 emph 48px (38px if >6 chars incl commas) count-up animation (ceil) + «د.ل» medium 16 muted; double rule 200 wide h4 border-t 1.5 + border-b 1 emph opacity .9. (gap8)
  - dl wrap gap-x20 gap-y12: «جمعنا» (count-up floor confirmedAmount), «المطلوب» Ei(target), «ساهم» «${contributorsCount} من ${membersCount}». dt 13 faint, dd figure tabular medium 17 ink.
  - Gs my-grain row (if mine non-empty): bg-paper-2 rounded-row px16 py12 gap14: single grain $o (pale if unconfirmed, grow if just confirmed) + title 15 semibold «وصلت مساهمتك» | «حبّتك في السنبلة»; sub 13 muted _s(confirmer) | «أكّدتها اللجنة، بارك الله فيك.» | «أكّدها الضامن، بارك الله فيك.»
  - actions col gap22: give button (xl 56, px28) «سجّل مساهمتك» | «سجّل مساهمة أخرى»; guarantor row gap12: avatar 42 chip/chip-ink display semibold 18 initial; col: 15 semibold clamp2 «الضامن: ${name}» | «أنت ضامن هذه الحالة»; 13 faint «يوصلها بيده» | «توصلها بيدك»; WA secondary link-button [phone icon «تواصل»] aria «تواصل مع ${name} على واتساب» (not own, phone present).
- body text (long summary) shown BELOW hero card on phone: 16/1.95 muted.
## Urgent card Js: bg-paper border 1.5 clay rounded-card px22 py20 gap16: chips [lock «فكّ رقبة»][category]; row gap20 Sunbula w56 + title (20 semibold clamp3) + «المتبقي ${rem} د.ل من ${target}» 15 muted + «الموعد الحرج: ${d month}» 15 clay-ink; Gs; actions col gap8: give «سجّل مساهمتك|سجّل مساهمة أخرى», text «التفاصيل» → /cases/:id.

## Date field nc (5376): label; box like text field (px16 gap10): displayed value ec("YYYY-MM-DD") → «d month YYYY» 16 tabular (ink) or placeholder (faint); calendar icon 19 muted; native date input overlay (min/max). iOS: DatePicker sheet/compact.
- tc() today "YYYY-MM-DD".

## Case wizard model rc: {track, category, summary, amount, familySize, urgent, criticalDate, fullName, phone, address, situation, evidence[], newEvidence, relationship, closeRelative}
- Validation ic(step):
  1: track «اختر نوع الحالة.»; category «اختر أقرب وصف للحاجة.»
  2: summary trimmed <10 «اكتب سطرًا على الأقل: ما الحاجة، وما الذي يسدّها؟»; FINANCIAL & invalid amount (bs) «اكتب المبلغ رقمًا، مثل 8000.»; familySize int 1..50 else «اكتب العدد رقمًا، من 1 إلى 50.»; urgent && criticalDate < today «هذا الموعد مضى — اختر موعدًا قادمًا.»
  3: fullName <2 «اكتب الاسم كما في الهوية.»; phone digits <7 «اكتب رقمًا تصل به اللجنة لأهل الحالة.»; address <5 «اكتب الحي والمدينة على الأقل.»; situation <10 «اكتب سطرًا على الأقل عن وضعهم.»; pending unadded evidence text «أضف هذا الإثبات أو ألغه، ثم نستمر.»
  4: relationship <5 «اكتب كيف تعرفهم، ولو بكلمات قليلة.»
- oc first invalid step (1..4) else 5 (review).
- Track labels sc: FINANCIAL «حالة مالية», IN_KIND_NEEDS «احتياجات عينية», NETWORK «حالة شبكة».
- Field labels cc: track «نوع الحالة», category «وصف الحاجة المختصر», summary «ما يقرؤه الأعضاء», targetAmount «المبلغ المطلوب», familySize «عدد الأفراد», criticalDate «الموعد الحرج», emergencyRequested «طلب فكّ رقبة», fullName «الاسم الكامل», phone «رقم الهاتف», address «الحي والمدينة», situation «وضع أهل الحالة», evidence «الإثباتات», conflictOfInterest «قريب من الدرجة الأولى», conflictOfInterestNote «صلة الضامن بأهل الحالة».
- Public fields lc [track, category, summary, targetAmount, familySize, criticalDate]; others tagged «للجنة والضامن فقط». Empty value «لم يُكتب». Booleans «نعم»/«لا». Amount «${vs} د.ل».
- Submission payload hc(values, original, version): {version, track, category, summary, targetAmount?, familySize, emergencyRequested, criticalDate?, conflictOfInterest, conflictOfInterestNote, beneficiary{fullName,phone,address,situation}, evidence[{description, providedByBeneficiaryConsent:true}]}. targetAmount: FINANCIAL → amount; else keep original if same track.
- Word diff _c (LCS on whitespace tokens, ≤600 tokens). Render xc: before = <del> line-through 1.5 clay-ink, text muted; after = <ins> bg-chip chip-ink, radius 4 px2.

## Change statuses yc: PENDING «ينتظر قراركم» solid; APPROVED «اعتُمد» tint; REJECTED «لم يُعتمد» quiet; WITHDRAWN «لم يُنظر فيه» quiet; APPLIED «قبل التقييم» quiet. (VERSION_CHANGED?)
- Problems bc: AMOUNT_BELOW_CONFIRMED «وصل للحالة أكثر من المبلغ المقترح، فلا يمكن اعتماده. أرجعه للضامن مع السبب.»; AMOUNT_LOCKED «اكتمل الجمع بعد أن أُرسل هذا التعديل، فلم يعد المبلغ يتغيّر. أرجعه للضامن مع السبب.»; TRACK_LOCKED «تغيّر وضع الحالة بعد أن أُرسل هذا التعديل، فلم يعد نوعها يتغيّر. أرجعه للضامن مع السبب.»; default «تغيّرت الحالة بعد أن أُرسل هذا التعديل، فلا يمكن اعتماده.»
- Diff row Cc: h3 15 semibold label (+ 13 faint «للجنة والضامن فقط» if private); two boxes (stacked on phone unless short field, then side-by-side): left quiet bg-paper-2 label «الآن» (pending) | «قبل»; right bg-paper inset 1px edge label «المقترح» | «بعد»; box rounded-row px16 py14 gap6, label 13 faint, value 16/1.9 ink pre-line. Evidence → bullet list, «لا شيء» when empty.

## /committee/cases/:id/change Dc (5865) — GET cases/{id}/changes → list (newest first?)
- Shell back {to:/committee, title: pending ? «تعديل على حالة» : «سجل التعديلات»}.
- states: loading skeleton (h44 row + h280 card) sr «نفتح التعديلات»; missing (404/400) Qo «هذه الحالة ليست هنا»/«ربما أن الرابط غير كامل.»/«إلى اللجنة»; error «لم تصلنا التعديلات»/«تأكّد من اتصالك، ثم جرّب مرة ثانية.»/«جرّب مرة ثانية»; empty «لا تعديلات على هذه الحالة»/«حين يعدّلها ضامنها، يظهر القديم والجديد هنا.»/«إلى الحالة» → /committee/cases/:id.
- toast-like status row (bg-panel rounded-row px16 py12 gap12 15/1.7, check 19 accent) after decision: «اعتُمد التعديل، والحالة الآن بنصّها الجديد.» | «أُرجع التعديل للضامن مع السبب. الحالة كما كانت.» | 409 «تغيّر هذا التعديل وأنت تقرؤه. هذا ما هو عليه الآن.»
- title row: K(case).title 17 semibold + link «افتح الحالة كاملة» 15 medium accent underline → /committee/cases/:id.
- Pending Tc: p 16/1.9 muted «اقترحه ${proposedByName} ${xs(proposedAt)}. يرى الأعضاء النص الحالي حتى تعتمدوا المقترح.»; diff list (gap24); problem alert; if viewerCanDecide: buttons [primary «اعتمد التعديل» (hidden if problem)] [secondary lg «لا نعتمده»] → reject form: textarea «لماذا لا تعتمدونه؟» max500 helper «يقرؤه الضامن، فيعرف ما يغيّره.» error «اكتب السبب ولو بكلمات قليلة.» (min 5); primary «أرجعه للضامن» + text «رجوع». Errors «ما قدرنا نحفظ القرار — جرّب مرة ثانية.» / offline «لست متصلًا الآن. أعد المحاولة حين يعود الاتصال.». Not decider: panel «أنت ضامن هذه الحالة، فيقرّر فيها عضو آخر من اللجنة.»
  - POST cases/changes/{changeId}/approve ; POST …/reject {reason}.
- Past changes: section «تعديلات سابقة» (only if pending exists); list of collapsible cards Ec: chip status; fields joined «، » 16 medium; «${proposedByName} ${xs} · اعتمده|أرجعه ${decidedByName} ${xs(decidedAt)}» 14 faint; chevron rotates; expanded: «السبب: » muted + reason; diff list.
- Change object: {id, status, changedFields[], before{...case fields}, after{...}, proposedByName, proposedAt, decidedByName?, decidedAt?, reason?, problem?, viewerCanDecide}.

## Draft hook Oc(key, initial): autosave to localStorage after 600ms & on pagehide; saveNow → saved yes/failed; clear; discard.

## Form controls
- Radio card kc: label rounded-row bg-paper px16 py14 gap14; selected inset 2px accent, else inset 1px edge. With icon: icon tile 44 rounded-button bg-chip accent; trailing: unselected ring 22 inset 1.5 edge (when ring), selected 22 circle bg-accent paper check 13 (stroke 2.6). Without icon: leading radio 22 (selected inset 2 accent + 10 dot accent). Title 15 semibold ink, hint 13 faint.
- Switch Ac: hit 52×44; track 52×30 capsule: on bg-solid (or clay-ink tone) / off inset 1.5 edge; knob 22 at top4 start4: on bg-paper moved 22 toward end (RTL → left); off bg-edge. 180ms ease-out. disabled opacity .45.
- jc inline error 13/1.5 clay-ink.
- Toggle card Mc: rounded-card bg-paper px18 py16; border inset 1px edge (clay & on → inset 1.5 clay, title clay-ink); row gap16 [title 16 semibold / hint 14/1.7 faint] + switch. Expandable children (grid rows animation 260ms) pt16 gap16.
- Track options Nc: FINANCIAL «حالة مالية» hint «مبلغ محدّد — علاج، دين، ترميم…» icon cash; IN_KIND_NEEDS «احتياجات عينية» «مواد وأغراض — مؤونة، أجهزة، أثاث…» icon inkind; NETWORK «حالة شبكة» «تحتاج معارف لا مالًا — عمل، طبيب، مشورة…» icon share. Choosing NETWORK clears urgent & criticalDate.

## Wizard step bodies (shared by /cases/new and /cases/:id/edit)
- Pc step "النوع": track radio cards (gap10, legend sr «نوع الحالة»; lockTrack shows only current) + error; fieldset legend 15 semibold «أقرب وصف للحاجة» mb10; category chips wrap gap8: min-h44 px16 capsule 15 medium; selected bg-solid on-solid; else bg-paper muted inset 1px edge. error.
- Fc step "الحاجة": textarea «وصف الحاجة» max1000 helper «اكتب الحاجة لا الأشخاص — هذا الوصف يراه الأعضاء.»; FINANCIAL: «المبلغ المطلوب» decimal maxLength 11 suffix «د.ل» helper «بالدينار الليبي، كما في تقدير التكلفة.» (readOnly when locked); «كم فردًا تخدم هذه الحالة؟» numeric maxLength 2 helper «قد يظهر للأعضاء في عنوان الحالة، بلا أسماء.»; non-NETWORK: clay toggle card «فكّ رقبة؟» hint «إنقاذ من ضائقة حرجة: دَين خانق، علاج لا يحتمل التأجيل، خطر داهم.» → expands: Ayah Jr (البلد 11–16); date field «الموعد الحرج» min today placeholder «إن كان له موعد» + error; 14/1.7 clay-ink «تُقاطع الطابور بموافقة اللجنة فقط، وتُفتح للجمع بجانب حالة التركيز.»
- Lc step "أهل الحالة": banner rounded-button bg-clay-wash clay-ink px16 py12 gap10 14 medium lock16 «هذه التفاصيل تراها اللجنة فقط — لا تظهر لأي عضو.»; «الاسم الكامل» max120 helper «الاسم كما في الهوية.»; «رقم الهاتف» tel ltr max30; «الحي والمدينة» max300 (phone stacked, gap20); textarea «وضع أهل الحالة» max2000 helper «من يعيل، وما الدخل، وما الذي جُرّب قبل هذا.»; «الإثباتات» h2 15 semibold; evidence rows (rounded-field bg-paper inset edge ps16 pe6 py8 gap12: report icon 20 accent; text 15 semibold; 13 faint «قدّمه أهل الحالة بأنفسهم»; remove X 16 muted aria «أزل: ${t}»); tertiary «أضف إثباتًا» (+) (max 20) OR add form Ic (rounded-row bg-paper border rule p16 gap14): field «ما الإثبات؟» max300 helper «صف الورقة أو الصورة واحتفظ بها عندك — تطلبها منك اللجنة إن احتاجتها.» error «صفه بكلمات قليلة، مثل: تقدير التكلفة من المقاول.» (min 5); checkbox 24 r7 «قدّمه أهل الحالة بأنفسهم» (error «لا نقبل إلا ما قدّمه أهل الحالة بأنفسهم.»); secondary «أضفه» + text «إلغاء». Footer note 14/1.8 faint «الصور المسموحة هي ما قدّمه أهل الحالة بأنفسهم، لمكان أو ورقة — لا يلتقط الأعضاء صورًا لأحد، ولا صور لأشخاص أبدًا.»
- Rc step "صلتك": field «ما صلتك بأهل الحالة؟» max500 helper «مثل: جيران قدامى، أعرفهم منذ 15 سنة. تقرؤه اللجنة فقط.»; toggle card «قريب من الدرجة الأولى؟» hint «إن كانوا كذلك يُعلَن للجنة، وتُستبعد من تقييم هذه الحالة.»; p 15/1.95 muted «إعلان تعارض المصالح ليس اتهامًا — هو حماية للأمانة ولك. اللجنة تُقدّر الصراحة.»
  (NOTE: there is NO separate "proofs upload" — evidence are text descriptions only; no photos uploaded.)

## /cases/:id/edit Kc→Wc (6598) — GET cases/{id}/content → {caseId, version, content{...}, pending{id, proposedAt, content}|null, lastDecision{status, reason, decidedAt}|null, needsApproval, trackLocked, amountLocked, confirmedAmount}
- Shell: active guarantees, hideTabs, back {to /cases/:id, title «تعديل الحالة»}. Content max-w760 gap24.
- Status block Hc: pending → panel card (rounded-card bg-panel px22 py20 gap12) «تعديلك عند اللجنة، أرسلته ${xs}. الحالة كما هي حتى توافق، وما تراه هنا هو نصّك المقترح: غيّره وأرسله من جديد إن شئت.» + text «اسحب التعديل». Else: rejected last → panel «لم تعتمد اللجنة تعديلك السابق» (15 semibold) + reason 16/1.9 + «${xs} · الحالة كما كانت» 13 muted; approved last → check + «اعتمدت اللجنة تعديلك الأخير ${xs}.» 15 muted; then 16/1.9 muted needsApproval ? «قيّمت اللجنة هذه الحالة، فيصلها تعديلك أولًا. تبقى الحالة كما هي، ويستمر الجمع، حتى توافق.» : «لم تقيّم اللجنة هذه الحالة بعد، فيُحفظ تعديلك مباشرة وتقرؤه بنصّه الجديد.»
- Form gap36 sections Vc (h2 display semibold 22 emph + note 15/1.8 muted, gap20): «النوع» (note if trackLocked «لم يعد نوع هذه الحالة يتغيّر. وصف الحاجة يتغيّر.»), «الحاجة» (note amountLocked & FINANCIAL «اكتمل الجمع، فالمبلغ ثابت.»), «أهل الحالة», «صلتك».
- Extra validation: FINANCIAL amount < confirmed → «وصلك ${vs} د.ل لهذه الحالة. اكتب مبلغًا لا يقلّ عنها.»
- VERSION_CHANGED → alert «تغيّرت الحالة بعد أن فتحتها هنا.» + underline button «افتح النص الحالي» (reload). Other error codes Bc: TRACK_LOCKED «لم يعد نوع هذه الحالة يتغيّر. أعده كما كان، ثم أرسل التعديل.»; AMOUNT_LOCKED «اكتمل الجمع، فلم يعد المبلغ يتغيّر.»; AMOUNT_BELOW_CONFIRMED «وصلك أكثر من هذا المبلغ. اكتب مبلغًا لا يقلّ عمّا أكّدته.»; DATE_PASSED «الموعد الحرج مضى — اختر موعدًا قادمًا.»; CASE_REJECTED «لم تقبل اللجنة هذه الحالة، فلا تُعدَّل.»; default zc «ما قدرنا نحفظ التعديل — جرّب مرة ثانية. ما كتبته محفوظ على هذا الجهاز.»; offline «لست متصلًا الآن. ما كتبته محفوظ على هذا الجهاز — احفظه حين يعود الاتصال.»
- Submit row: primary needsApproval ? «أرسل التعديل للجنة» : «احفظ التعديل» (disabled if unchanged or version conflict) + 13/1.7 faint centered: unchanged «لم تغيّر شيئًا بعد.» else «يبقى النص السابق في سجل الحالة عند اللجنة.»
- PUT cases/{id}/content body hc(...version) → {pending?...}. DELETE cases/{id}/content/pending (withdraw).
- Withdraw dialog Uc: «تسحب التعديل؟» / «لا تنظر فيه اللجنة، وتبقى الحالة كما هي الآن.» / error «ما قدرنا نسحبه — جرّب مرة ثانية.» / primary «نعم، اسحبه» + text «رجوع».
- Saved Gc: centered pt32 gap16: 56 circle bg-chip accent check 26; h1 display semibold 26/1.45 emph «وصل تعديلك إلى اللجنة» | «حُفظ التعديل»; 16/1.9 muted «تبقى الحالة كما هي حتى يوافق أحد أعضائها، ونخبرك بالقرار.» | «الحالة الآن بنصّها الجديد.»; primary «إلى الحالة».
- NOTE API diff vs brief: brief lists GET/POST cases/{id}/changes; bundle uses PUT cases/{id}/content and DELETE cases/{id}/content/pending for guarantor edits.
- Edit route states (Kc): not canEdit / errors in Xo(active guarantees, back {to /cases/:id|/guarantor, title «تعديل الحالة»}): missing «لا تعديل هنا»/«يعدّل الحالة ضامنها وحده.»/«إلى الحالات» → /cases; error «لم تصلنا الحالة»/«تأكّد من اتصالك، ثم جرّب مرة ثانية.»/«جرّب مرة ثانية»; loaded but !canEdit «لم تُقبل هذه الحالة»/«ما رفضته اللجنة لا يُعدَّل. اقرأ سببها، ثم اطرح الحالة من جديد إن تغيّر الأمر.»/«اقرأ السبب» → /cases/:id; loading skeleton h60 + h320 cards sr «نفتح الحالة».

## /cases/:id case detail ol→al (6947–7299). GET cases/{id}.
- Network chips qc: JOB_SEEKING «يحتاج عملًا», MEDICAL «يحتاج طبيبًا».
- Status mapping $c(case) → {title (back header), from (breadcrumb/back target), chip, tone, next}:
  SUBMITTED|UNDER_REVIEW: «عند اللجنة», from ضامناتي(/guarantor), chip «تراجعها اللجنة» quiet, next «نخبر الضامن بالقرار حين يصدر.»
  REJECTED: «قرار اللجنة», /guarantor, «لم تُقبل» quiet, null
  APPROVED+NETWORK: «على لوحة الشبكة», /cases/network, chip qc[cat] ?? «حالة شبكة», tint, «العروض تصل للضامن وحده.»
  APPROVED: «حالة في الطابور», /cases, chip «في الطابور — ${B(queuePosition)}» | «في الطابور», tint, «تُفتح للجمع حين تكتمل حالة التركيز.»
  FOCUS: «فكّ رقبة» | «حالة التركيز», /cases, chip same, lock|solid, null
  DELIVERING: «اكتمل الجمع», /cases, «اكتمل الجمع» gold, «يُوثَّق التسليم قبل ${d month}.» if deliveryDueAt
  RESOLVED: «سُلّمت الأمانة», /cases/network|/cases, «سُلّمت · موثّقة» tint, «بقي تقرير الأثر، وبه تكتمل.»
  CLOSED: «حالة مكتملة», /cases/done, «مكتملة» gold, null
- Tab active: from==ضماناتي ? guarantees : cases. Back note (APPROVED & queuePosition) = B(pos) e.g. «الثانية».
- "أين وصلت؟" journey el: NETWORK labels [طُرحت, راجعتها اللجنة, على لوحة الشبكة, يكتب الضامن ما تغيّر], current {SUBMITTED/UNDER_REVIEW/REJECTED:1, APPROVED/FOCUS/DELIVERING:2, RESOLVED:3, CLOSED:4}. Else [طُرحت, راجعتها اللجنة, في الطابور, نجمع, يوصلها الضامن] current {SUB/UR/REJ:1, APPROVED:2, FOCUS:3, DELIVERING:4, RESOLVED:4, CLOSED:5}; emergency & current>2 → drop «في الطابور», current-1.
  Card tl: as card px18 py14; h2 display semibold 20 emph mb10 «أين وصلت؟»; vertical list gap2 rows min-h40 gap12: 22 circles (done bg-solid check 12; current inset 2 accent + 8 dot; future inset 1.5 edge); label 15 (current semibold ink; done medium ink; future medium faint). (index < current = done, == current = current; CLOSED current 5 → all done.)
- Facts rl (dl wrap gap-x28 gap-y12; dt 13 faint nowrap; dd 18 medium ink tabular): target & not delivering/closed → «المطلوب» «${Ei} د.ل»; FOCUS → «جمعنا» «${floor} د.ل», «ساهم» («لا أحد بعد» | W(n, عضو)); APPROVED → «تقييم اللجنة» score.toFixed(1) (if effectiveScore), «على اللوحة منذ»|«في الطابور منذ» ds(days since approvedAt|createdAt); done states → CLOSED «اكتملت في» Oi(closedAt|updatedAt), «المدّة» W(monthsActive, شهر), «ساهم» W(n, عضو).
- Sunbula il: NETWORK/REJECTED none; FOCUS with target → {fill, ss}; DELIVERING/RESOLVED/CLOSED → {7, «اكتملت السنبلة»}; else {0, «تبدأ حين يحين دورها»}.
- PHONE LAYOUT (main): back header (title, note); chips row gap8 [status chip][quiet category chip unless NETWORK chip equals it][lock «فكّ رقبة» if emergency & not FOCUS]; h1 display semibold 28/1.45 emph = title; Seal 180 + line 14 muted (centered, gap12); body 16/2 muted pre-line; emergency FOCUS critical date 15 clay-ink «الموعد الحرج: d month»; facts; FOCUS → give button «سجّل مساهمتك» (opens contribution sheet).
  - CLOSED: section «ماذا تغيّر؟» + card px22 py20 gap14: 17/2 outcomeStory (ink) or faint «وصلت الأمانة لأهلها. تراجع اللجنة قصتها قبل نشرها هنا.»; «مرجع الإثبات: {deliveryReferenceCode}» 13 faint.
  - REJECTED: card «ما كتبته اللجنة لك» (display semibold 20 emph) + reason 16/2 ink | «لم تكتب اللجنة سببًا.» + 13 faint «هذا السبب لك وحدك وللجنة.»
  - Guarantor section (aria «الضامن"): avatar 42 + [15 semibold «أنت ضامن هذه الحالة» | «الضامن: ${name}»; 13 faint «تعرف أهلها وتوصلها بيدك» | «يعرف أهل الحالة ويوصلها بيده»] + (own & not rejected: secondary «عدّل الحالة» → /cases/:id/edit) | (WA «تواصل»); full-width 14/1.8 muted o.next; own with pending edit: «لك تعديل عند اللجنة. تراه أنت وهي فقط، ويبقى هذا النص حتى توافق.»
  - CONTEXT below on phone: journey card tl (unless REJECTED); privacy card (as card px20 py18 gap10 14/1.85 muted, lock 16) «ما تراه وصف بلا أسماء. هوية أهل الحالة عند اللجنة والضامن فقط.»
- Loading/err (ol): back {to /cases, title «الحالة»}; missing «هذه الحالة ليست هنا»/«ربما تغيّر حالها، أو أن الرابط غير كامل.»/«إلى الحالات»; failed «لم تصلنا الحالة»/«تأكّد من اتصالك، ثم جرّب مرة ثانية.»/«جرّب مرة ثانية»; skeleton chip 128×32, hero h320, card h78.
- NOTE: the network-offer form is NOT in case detail; it's a sheet ul opened from the network board.

## Segmented control cl (7325): container rounded-row bg-panel p4 gap4; moving indicator rounded-10 (tabs: bg-solid; segmented: bg-paper + shadow) slides 220ms; buttons min-h44 rounded-10 15px: tabs px20 (selected text-on-solid semibold), segmented flex-1 px8 (selected ink semibold); unselected medium muted; optional count figure 13 opacity .8. ll = tabs variant (self-start, scrollable).

## Network offer sheet ul (7389): Xa sheet; draft key offer:{uid}:{caseId}. Header: 14 faint qc[cat] ?? category; h2 display semibold 23/1.45 ink clamp3 title (close X desktop only). Textarea «كيف تقدر تعاون؟» max1000, error «اكتب سطرًا على الأقل، ليعرف الضامن كيف تعاون.» (min5). Lock note 14/1.8 muted «يصل للضامن وحده، وهو من يربطك بأهل الحالة إن رأى ذلك مناسبًا.» Error box (rounded-button clay-wash clay-ink inset clay px16 py12 15/1.7) «ما قدرنا نرسل عرضك — جرّب مرة ثانية.» / offline «لست متصلًا الآن. ما كتبته محفوظ، أرسله حين يعود الاتصال.» Primary «أرسل العرض للضامن». POST cases/{id}/offers {offerText}; 409 treated as sent.

## /cases tabs dl: queue /cases, network /cases/network, done /cases/done. Lines fl: queue «حالة واحدة تُجمع، والبقية تنتظر دورها بإنصاف.»; network «حالات تحتاج معارف لا مالًا — معرفتك قد تكون هي الصدقة.»; done «قصص الأثر بلا أسماء ولا مبالغ — نحفظ الخير ونستر أهله.»
- Card press style pl: active scale .99.

## /cases, /cases/network, /cases/done El (7820) — GET cases/board → {focus[], emergencyReviews[], waiting[], network[], completed[], completedThisYear, averageMonths|null, awaitingReview}. Cached; reload on focus/online.
- PHONE: title row min-h48 space-between: h1 display semibold 28/1.35 emph «الحالات» + (queue tab only) secondary [+ «اطرح حالة»] → /cases/new.
- Tabs ll (aria «أقسام الحالات"): «الطابور» count focus+waiting; «لوحة الشبكة» count network; «المكتملة» count completed. Changing tab = navigate replace.
- offline/error notices (same copy as home). Loading skeleton: card h150, row h84, row h84 sr «نحمّل الحالات». Error w/o data: Qo «لم تصلنا الحالات» / «حين يعود الاتصال نفتحها لك.» | «الخلل عندنا لا عندك.» / «جرّب مرة ثانية».
- QUEUE yl: focus cards gl (link to /cases/:id): bg-paper rounded-card shadow border rule + border-start 4 (accent; clay if emergency) px18 py18 gap12; row: chip lock «فكّ رقبة» | solid «حالة التركيز», tint category, ms-auto 13 faint «تُجمع الآن»; then row wrap gap-x24 gap-y12: col (min-w200) title display semibold 22/1.45 clamp3 + 14/1.6 muted meta joined « · »: [«المتبقي ${ceil} د.ل» | «احتياجات عينية» when no target], [ji(monthsActive)], [«الضامن ${name}»]; mini sunbula row la (if target) aria «السنبلة: …».
  - emergency review cards _l: article border 1.5 clay rounded-card p18 gap10: chip lock «فكّ رقبة» + 13 clay-ink «تراجعها اللجنة الآن»; h2 display semibold 21/1.45 clamp3; 14/1.8 muted «إن اعتمدتها اللجنة، تُفتح للجمع بجانب حالة التركيز — لأن إنقاذ إنسان مقدَّم على كل ترتيب.»
  - waiting: section «في الانتظار» note «تُفتح بالترتيب»; ol gap8 rows vl (link): bg-paper border rule rounded-row px16 py14 gap16: position circle 36 inset 1.5 edge 15 ink (aria «الدور n»); col gap6: title 16 semibold/1.5 clamp2; row: chip category + 14 muted hl(«المطلوب», target) → «المطلوب ${amt} د.ل» | «احتياجات عينية»; trailing score figure 20 medium emph toFixed(1) + 13 faint «تقييم اللجنة» (if effectiveScore).
  - empty waiting: Qo «لا أحد ينتظر الآن» / «الطابور فارغ[ بعد حالة التركيز]. إن عرفتَ أهل حاجة بنفسك، كن ضامنهم.» / «اطرح حالة».
  - CONTEXT (queue tab, phone, below list): card px22 py20 gap8: h2 display semibold 20 emph «كيف يُرتّب الطابور؟» + 15/1.9 muted «تقييم اللجنة على خمسة محاور يحدّد الأولوية — لا أقدمية ولا واسطة. حالة «فكّ رقبة» وحدها تُقاطع الترتيب.» (stats card & ayah الإسراء 26 desktop only: «اكتملت هذا العام» («لا شيء بعد» | W(n, حالة)), «متوسّط الاكتمال» (W(m, شهر) | «${m} شهر»), «بانتظار المراجعة»).
- NETWORK: phone line 15 muted «معرفتك قد تكون هي الصدقة.»; list gap16 of cards xl (as card p18 gap12): stale → li waiting «ما زالت تنتظر منذ ${W(days, يوم/يومين)} — لعلّ معرفتك تصلها.»; row gap10: icon tile 40 r11 bg-chip accent (JOB_SEEKING briefcase, MEDICAL stethoscope, else share) + chip qc[cat] ?? cat + ms-auto 13 faint fs(daysWaiting) («اليوم» | «منذ …»); h2 link display semibold 22/1.45 clamp3 → /cases/:id; body 15/1.85 muted clamp5; footer min-h48 wrap gap-x12: guarantor → link «افتحها في ضماناتي» (15 semibold accent underline → /guarantor) + 13 faint «أنت ضامنها، والعروض تصلك وحدك»; offered → status (check) «وصل عرضك للضامن» 15 semibold accent + «العرض يصل للضامن وحده»; else primary md px20 «أقدر أعاون» (opens offer sheet) + «العرض يصل للضامن وحده».
  - empty: Qo «لا أحد يطلب معرفة الآن» / «حين يحتاج أحد عملًا أو طبيبًا أو مشورة، يظهر هنا — ومعرفتك قد تكون هي الصدقة.» (no action)
- DONE: list gap16 of Sl (link card as px18 py18 gap10): row gap8: sunbula w26 filled 7 + 13 faint «${Oi(closedAt|updatedAt)}[ · ${W(months, شهر)}]» + ms-auto gold chip «مكتملة»; title display semibold 22/1.45 clamp3; story 15/1.85 pre-line clamp6 (muted | faint placeholder «وصلت الأمانة لأهلها. تراجع اللجنة قصتها قبل نشرها هنا.»); «مرجع الإثبات: {code}» 13 faint.
  - empty: «لم تكتمل حالة بعد» / «حين تكتمل أول حالة، تبقى قصتها هنا بلا أسماء ولا مبالغ.»
- Network item fields: id, category, summary, familySize, isStale, daysWaiting, viewerIsGuarantor, viewerOffered.

## Ledger helpers
- Methods Dl (same labels), Ol report «تقرير تسليم» (entries without method); Al kind DISBURSEMENT «صرف» else «مساهمة»; jl month name only.
- Entry state chip Ml: AWAITING_GUARANTOR quiet «بانتظار الضامن»; DOCUMENTED tint «موثّقة»; else tint «أكّدها الضامن».
- Fl datetime: «اليوم|d month h:mm صباحًا|مساءً».
- Summary Il: section bg-spine rounded-hero px20 py22 gap14: row h2 display semibold 19 spine-ink «دورة ${month year}» + 13 spine-muted «بالدينار الليبي»; dl wrap gap12 three: «جُمع ومؤكّد» confirmedTotal, «صُرف» disbursedTotal, «مُرحّل للدورة القادمة» rolledOverTotal — dt 13 spine-muted, dd figure medium 22 spine-ink Ei().
- Entries q: header h2 display semibold 17 emph «حركات الدورة» + 14 faint W(n, حركة). Phone list gap8: row bg-paper rounded-row px14 py12 gap12: icon slot js(kind) 42/20; col: 15 semibold «${مساهمة|صرف} · ${method label}»; 13 faint tabular clamp2 «${d month} · ${caseSummary}»; trailing state chip. (Desktop table cols الحركة/الطريقة/الحالة/الوضع/المرجع; ref «—» when none.)
- Audit Rl: card px22 py20: h2 display semibold 19 emph mb6 «مطابقة الدورة»; rows min-h36: «وصلت كما سُجّلت» matched, «فروقات» mismatched (14 muted / figure 15 medium).
- Ledger skeleton J: panel hero (line 45% h18; 3 boxes h26) + 4 rows (42 slot + 2 lines) + 14 faint centered «نجمع الحركات…».

## /ledger Y (8218)
- Month state: current = today "YYYY-MM"; list from GET cycles (months) merged with current, sorted desc. GET cycles/{month}/ledger → {isOpen, summary{month, confirmedTotal, disbursedTotal, rolledOverTotal}, entries[{kind CONTRIBUTION|DISBURSEMENT, method?, date, caseSummary, state, referenceCode?}], audit{matched, mismatched}}. Per-month cache (with fetched-at).
- PHONE ORDER: header col gap6: h1 display semibold 26/1.35 emph «السجل» + 15 muted «أمانة كاملة للجمع، وستر كامل للأشخاص.»; month chips (if >1 month) horizontal scroll -mx20 px20 gap8: chip solid (selected) / quiet; label = month name only if same year & not selected, else «month YYYY».
  - offline notice: «لست متصلًا الآن.» + (cached) « نعرض آخر ما حفظناه، ${Fl(at)}.»; error w/ cache: «ما قدرنا نحمّل السجل — جرّب مرة ثانية.»; loading skeleton J; error no data Qo «لم تصلنا الصفحة»/«حين يعود الاتصال نفتح السجل لك.» | «الخلل عندنا لا عندك. حركاتك محفوظة كما هي.»/«جرّب مرة ثانية».
  - data: spine summary card Il (shown unless empty & all totals 0). Empty entries: open → Qo «الدفتر مفتوح، والصفحة بيضاء» / «أول مساهمة في دورة ${monthName} تُسجَّل هنا — بلا اسم ولا مبلغ.» / «اذهب لحالة التركيز» → /home; closed → «لا حركات في هذه الدورة» / «لم تُسجَّل فيها مساهمة ولا صرف.». Else: privacy row gap14 (eye-off 19 muted) 14 muted «لا أسماء ولا مبالغ فردية في هذا السجل — المبلغ الفردي لا يراه إلا صاحبه، وللتحقّق: ضامن الحالة واللجنة والمدقّق والإدارة.» + entries q.
  - CONTEXT below on phone: audit card Rl «مطابقة الدورة» (only). (cycles list + ayah النساء 58 desktop.)
- NOTE: brief says ledger has "my contributions" — NOT here; "my contributions" lives in /me#contributions.

## /cases/new/:step? Wl (8521) — 5 steps X [النوع, الحاجة, أهل الحالة, صلتك, الأمانة]
- Draft key case:{uid} (localStorage). GET cases/submission → {canSubmit, activeCases, limit}. Step out of range → redirect to first invalid step oc().
- Shell: active guarantees, hideTabs, back {title «طرح حالة», to: back handler, note «${step} من 5»} (note hidden when blocked).
- Blocked (canSubmit false): Qo «بين يديك ${W(activeCases, حالة)} الآن» / «يضمن العضو ${W(limit, حالة two «حالتين»)} على الأكثر في وقت واحد، ليعطي كل حالة حقّها. حين تكتمل واحدة، اطرح التالية.» / «إلى ضماناتي».
- Body max-w760 gap20: stepper Ir labels X (5 → non-current labels hidden on narrow; aria «خطوات طرح الحالة»); step1 & existing draft: panel row (rounded-row bg-panel ps16 pe8 py4) 15/1.7 «هذه مسودّتك من المرة الماضية.» + text button «ابدأ من جديد» → dialog Ul «نبدأ من جديد؟» / «تُمسح المسودّة من هذا الجهاز، ولا يمكن استرجاعها.» / primary «نعم، امسحها» + text «رجوع».
  - form gap24; step content gap20 fade-in:
    1: p 16/1.95 muted «أنت الضامن — تحمل الأمانة من الطرح إلى التوثيق. ما نوع الحالة؟» + Pc.
    2: Fc. 3: Lc. 4: Rc.
    5: Vl «الأمانة»: centered gap20: Seal 120 filled 0; h2 14 normal faint «شهادة الأمانة»; p display semibold 26/1.75 emph balance «أشهد أن ما ذكرتُ حقّ، وأني أحمل هذه الأمانة كاملة: أستلم، وأوصل، وأوثّق — والله على ما أقول شهيد.»; Ayah Hr (النساء 58); failure alert box; HOLD button 2000ms texts ready «اضغط مطوّلًا للتوقيع», holding «واصل الضغط…», done «نرسلها للجنة», aria «اضغط مطوّلًا لتوقيع شهادة الأمانة»; 14 faint «اضغط مطوّلًا — ثانيتان، لحظة متأنية». Hold complete → POST cases.
  - actions: step<5 primary «نستمر» (validates; scroll to first error) ; 13 faint centered «تُحفظ مسودّتك تلقائيًا على هذا الجهاز».
- POST cases body {track, category, summary, targetAmount?, familySize, emergencyRequested, criticalDate?, conflictOfInterest, conflictOfInterestNote, beneficiary{…}, evidence[…]}. Errors: «ما قدرنا نرسل الحالة — جرّب مرة ثانية. كل ما كتبته محفوظ على هذا الجهاز.» / offline «لست متصلًا الآن. كل ما كتبته محفوظ على هذا الجهاز — وقّع حين يعود الاتصال.»; 400 → refetch submission (may become blocked). Hold button re-keys to reset.
- Success Hl (full screen, no shell): centered gap20 px24 py40: Seal 160 filled 0; h1 display semibold 28/1.45 emph «وصلت الحالة إلى اللجنة»; p max-w340 16/1.9 muted «تُراجع بسرّية تامة، ونوافيك بالقرار. شكرًا لأنك حملت الأمانة.»; primary xl w-full max342 «العودة لضماناتي» → /guarantor.

## Contribution confirm (guarantor/committee)
- Kl: POST contributions/{id}/confirm body {} or {confirmedAmount}.
- Different-amount dialog ql: «وصلك مبلغ مختلف؟» / «سجّل ${name} مبلغ ${vs(amount)} د.ل. اكتب ما وصلك فعلًا، فهو الذي يُحتسب للحالة.» / field «المبلغ الذي وصلك» suffix د.ل (errors «اكتب المبلغ بالأرقام، مثل 250.» / «ما قدرنا نحفظ التأكيد — جرّب مرة ثانية.») / primary «أكّد الاستلام» + text «رجوع».
- Row Jl: li bg-paper rounded-row px16 py14 gap10 (confirmed opacity .8): row gap14 wrap: icon slot 44/21; col: 15 semibold «${name} · ${method}[ — items joined «، »]»; caption 14 muted clamp2; 13 faint «${xs(createdAt)}[ · ${ref}]»; amount figure 17 medium «${vs} د.ل» (non in-kind); confirmed → accent check «${confirmedLabel=أكّدتها}» 14 semibold; open → primary md (min-h44 px20 15) «أكّد الاستلام» (failed: secondary + refresh icon «أعد المحاولة») aria «أكّد استلام مساهمة ${name}» + text 14 «وصلني مبلغ آخر» (narrow) → dialog. Confirmed with different amount: 13 faint «سُجّلت ${vs(amount)} د.ل، والمحتسب ما وصل.» blocked + note: 14/1.7 muted note. failed: alert box «ما قدرنا نحفظ التأكيد — جرّب مرة ثانية.»
- Yl days: ≤10 «n أيام» else «n يومًا».
- Committee section Xl: GET contributions/awaiting-confirmation filter confirmAs==="COMMITTEE"; h2 display semibold 17 emph «مساهمات الضامنين لحالاتهم» + 14/1.8 muted «الضامن لا يؤكّد مساهمته بنفسه. تحقّق منها معه أو من كشف الحساب، ثم أكّدها.»; list gap8 of Jl (name contributorName, caption caseSummary).
- Stories Zl: GET cases/outcome-stories (continues…)
- Stories section Zl: GET cases/outcome-stories → [{caseId, category, summary, familySize, guarantorName, filedAt, viewerCanPublish}]; h2 «قصص أثر بانتظار النشر» + 14 muted «اقرأها قبل الدائرة: لا اسم، ولا مبلغ، ولا ما يكشف أهل الحالة.»; link rows (bg-paper border rule rounded-row px16 py14): title 16 semibold clamp2; 14 faint «كتبها ${guarantorName} · ${xs(filedAt)}»; trailing 15 semibold accent «اقرأها» | quiet chip «أنت ضامنها». → /committee/cases/:id/story
- Pending changes section Ql: GET cases/changes → [{id, caseId, category, summary, familySize, proposedByName, proposedAt, changedFields, viewerCanDecide}]; h2 «تعديلات تنتظر قراركم» + «يبقى النص الذي قيّمتموه منشورًا حتى تعتمدوا الجديد.»; rows: title; 14/1.6 faint «${name} · ${xs} · ${fields joined «، »}»; trailing «قارنه» | chip «أنت ضامنها». → /committee/cases/:caseId/change

## /committee $l (9023) — NOTE uses legacy tokens: bg-surface(=paper), border-card-border, text-text-*, chip-bg etc.
- Data: GET cases (filter has guarantorId && status SUBMITTED|UNDER_REVIEW) ; GET cases/delivery-follow-up → [{id, summary, guarantorFullName|Username, daysSinceFunded|null, isDeliveryOverdue}].
- PHONE ORDER: h1 display BOLD 24 (text-2xl) text-emphasis «مراجعة اللجنة» + 14 faint «${n} حالات بانتظار المراجعة» (literal, not pluralized); sections: changes Ql; guarantor-own contributions Xl; stories Zl; follow-up «متابعة التسليم» (display semibold 16) + 12 faint «حالات اكتمل تمويلها ولم يصل تقرير تسليمها بعد — اطمئنّوا على الضامن برفق، بلا استعجال.» + cards (bg-surface rounded-card border card-border px24 py16 gap6): summary display semibold 16 + 12 secondary «منذ ${Yl(days)}»; 12 faint «الضامن: ${name}[ — تجاوز 14 يومًا، والمساهمات لحالاته متوقفة حتى يُوثّق.]»; then h2 17 «بانتظار المراجعة» mt8; loading 2×h80 skeleton cards; empty Qo «لا حالات بانتظار المراجعة» / «حين تصل حالة جديدة من ضامن، تظهر هنا.»; cards (px24 py20 gap6): summary display semibold 16 + 12 faint «وصلت ${xs(createdAt)}» | «قيد المراجعة»; 12 faint «الضامن: …»; lock chip «يطلب فكّ رقبة» (emergencyRequested && !isEmergency). → /committee/cases/:id
- CONTEXT (below): chip-bg box rounded-card px16 py12 12px centered «للجنة فقط — هنا وحدها تظهر الهويات كاملة. كل ما تراه أمانة عندك.»
- Committee hub has no tabs/back; tab "اللجنة" active.

## /committee/cases/:id ou (9202) — GET cases/{id} (committee view with guarantorId, beneficiary{fullName,address,situation,evidence[{id,description}]}, version, scoredAt, effectiveScore, deliveryReport{notes,deliveredOn,receiptNumber}, deliveryReferenceCode, conflictOfInterest(+Note), emergencyRequested, isEmergency, criticalDate, familySize, fundingProgress{confirmedAmount,targetAmount,percentFunded}) + GET cases/{id}/emergency → {isEmergency, promoted, approvalsCount, approvalsNeeded, approvedByUsernames[]}.
- Score axes ru (default 3 each, 1–5): severity «شدّة الحاجة» «الأثر إن لم تُحلّ الحالة — سجن، مرض مهمل، تشرّد = 5»; urgency «الاستعجال» «موعد صارم خلال أيام = 5»; completability «إمكانية الإتمام» «كلما اقتربت الدائرة من إغلاق الحالة كاملة، ارتفع التقييم»; alternatives «غياب البدائل» «لا مصدر مساعدة واقعي آخر = 5»; empowerment «التمكين» «مساعدة تُنهي الحاجة أعلى من مساعدة تُؤجّلها فقط». Average toFixed(1).
- Score row nu: py12 border-b divider: name 14 semibold + value display bold 16 emph; 5 buttons flex-1 h44 rounded-field border 1.5 12 semibold (selected chip-bg-solid/on-solid; else surface/secondary/border-quiet); hint 12 faint.
- iu: «وصلت اليوم» | «وصلت أمس» | «وصلت منذ ${n} يومًا».
- au (409 conflict) «عدّل الضامن الحالة بعد أن فتحتها. هذا نصّها الجديد: اقرأه، ثم قرّر.»
- PHONE ORDER (main): header row: h1 display bold 24 «مراجعة حالة» + 14 faint «كل ما تراه أمانة عندك.»; link «سجل التعديلات» → change page; chip-bg pill 12 iu(createdAt).
  - hero card (bg-surface rounded-hero border p32 gap20): beneficiary.fullName (or summary) display semibold 20; 14 faint «${address} · ${category}»; amount box (bg-background rounded-card px20 py16 min-w160) «المطلوب» 12 faint + display bold 20 «${amt} د.ل»; emergency request clay box «يطلب الضامن أن تُعامل حالةَ فكّ رقبة.[ الموعد الحرج: d month.]»; «ما يقرؤه الأعضاء[ · أفراد الأسرة: n]» + summary 15/1.9; «صلة الضامن بأهل الحالة» + note; «وصف الحاجة» (12 faint) + situation 14 loose secondary; «الإثباتات» + evidence pills (bg-background border rounded-11 px16 py12 report icon 17); «تقرير التسليم» + notes + «سُلّمت في d month · إيصال رقم X · REF»; divider; guarantor row: avatar 36 chip-bg display bold 14 initial + «الضامن: name» 14 semibold; chip «تعارض مصالح» | «لا تعارض مصالح».
  - emergency card (when emergency info && !promoted && track≠NETWORK): if isEmergency: lock chip «فكّ رقبة» + «${count} من ${needed} موافقات» 12 faint; error; button emergency full «وافق على التصعيد» (unless already approved or guarantor). else collapsed: emergency outline button «علّمها فكّ رقبة» → form: title «علّمها فكّ رقبة», textarea placeholder «سبب التصعيد — ما الذي يجعل هذه حالة فكّ رقبة؟», buttons emergency «تأكيد التصعيد» (disabled empty) + tertiary «تراجع». Errors «ما قدرنا نسجّل التصعيد — جرّب مرة ثانية.» / «ما قدرنا نسجّل موافقتك — جرّب مرة ثانية.»
  - decision card (scored && UNDER_REVIEW): «قرار اللجنة»; label «سجلّ القرار — المسوّغ» textarea placeholder «حاجة موثّقة بتقدير مقاول، موعد حرج قبل الشتاء، وضامن معروف بلا تعارض. أولوية واضحة.»; 12 faint «المسوّغ إلزامي — يُحفظ في سجل قرارات اللجنة.»; error «ما قدرنا نحفظ القرار — جرّب مرة ثانية.»; primary full «اعتمد» (≥5 chars); tertiary «أعد للضامن لاستكمال النواقص» (REJECTED with reason → /committee).
  - APPROVED NETWORK: «هذه الحالة على لوحة الشبكة: تصل العروض لضامنها وحده، ولا تدخل الطابور ولا تُنشر حالةَ تركيز.»
  - APPROVED non-network: «نشر كحالة تركيز»: no focus → «لا توجد حالة تركيز حاليًا — يمكن نشر هذه الحالة مباشرة.»; focus preemptable → «حالة التركيز الحالية «${summary}» بلا مساهمات مؤكدة، وهذه الحالة مرتبة أعلى منها في الطابور — يمكن إنزالها لإخلاء الخانة.» + secondary «أنزل حالة التركيز الحالية» (POST cases/{focusId}/demote-focus; err «ما قدرنا ننزّل الحالة الحالية — جرّب مرة ثانية.»); else «حالة التركيز الحالية «${summary}» لديها مساهمات مؤكدة — محمية بقاعدة تبذير، ولا يمكن استبدالها حتى تكتمل.»; primary «انشر كحالة تركيز» (disabled while a focus exists) → PATCH status FOCUS; err «ما قدرنا ننشر الحالة — قد تحتاج إنزال حالة التركيز الحالية أولًا.»
  - FOCUS: «التسليم»: with percent: «جُمع ${c} من ${t} د.ل — ${pct}%» + 12 faint «تنتقل الحالة تلقائيًا إلى التسليم حين يكتمل تمويلها بتأكيد الضامن. ثم تنشر اللجنة حالة التركيز التالية بقرار منفصل.»; without target: «حالة بلا مبلغ محدّد — تنقلها اللجنة إلى التسليم حين تكتمل احتياجاتها.» + secondary «انقل إلى التسليم» (PATCH status DELIVERING; err «ما قدرنا ننقل الحالة — جرّب مرة ثانية.»)
  - CONTEXT (below on phone): «ورقة التقييم» display semibold 14 + solid pill «للجنة فقط»; card px20 py8 with 5 axes + «متوسّطك» + display bold 24 avg; guarantor → ayah-panel box «مُستبعَد — ضامن الحالة»; else error 12 danger + primary full «اعتمد التقييم» (POST cases/{id}/score {...axes, version}; 409 → au; err «ما قدرنا نحفظ التقييم — قد تكون أنت ضامن هذه الحالة.»); «آخر تقييم — YYYY-MM-DD · المتوسط المسجَّل x.x».
  - loading: skeleton h160 + h96.
- API: PATCH cases/{id}/status {status, version?, reason?} (brief said PUT); POST cases/{id}/score; POST cases/{id}/emergency/flag {reason}; POST …/emergency/approve {version}; POST cases/{id}/demote-focus.
- Story rules lu (story review): «لا اسم، ولا اسم عائلة أو شارع أو مدرسة.» «لا مبلغ، ولا ما يُقدَّر به المبلغ.» «لا تفصيل يعرف به الجار أو القريب من هم.» «الأثر كما كتبه الضامن: نحذف ما يكشف، ولا نزيد.» min 10 chars (su), cu=3000.

## /committee/cases/:id/story du→uu (9957). GET cases/{id}/outcome-story → {caseId, category, summary, familySize, notes (guarantor text), guarantorName, filedAt, publishedStory|null, viewerCanPublish}. PUT cases/{id}/outcome-story {story} (brief said POST).
- Shell active committee, hideTabs, back {/committee, «قصة الأثر»}. draft key story:{uid}:{caseId}.
- Main: row chip (tint «منشورة» | quiet «بانتظار النشر») + 15 muted title; panel card (rounded-card bg-panel px22 py20 gap10): «ما كتبه الضامن» 15 semibold; notes 16/2 ink pre-line; 13 muted «${guarantorName} · ${d month} · يبقى عند اللجنة كما هو».
  - canPublish: textarea «ما تقرؤه الدائرة» max3000 helper «احذف ما يكشف أهل الحالة. إن كان النص سليمًا، انشره كما هو.» error «اكتب سطرًا على الأقل.» (≥10); text button «أعد نص الضامن» (when edited); error alert (403 «لا تنشر قصة حالة أنت ضامنها. ينشرها عضو آخر في اللجنة.»; else «ما قدرنا ننشر القصة — جرّب مرة ثانية. تعديلك محفوظ على هذا الجهاز.»; offline «لست متصلًا الآن. تعديلك محفوظ على هذا الجهاز.»); primary «انشر التعديل» | «انشر القصة» (disabled if equals published) + 13 faint «منشورة بهذا النص. عدّله لتنشره من جديد.» | «تظهر فورًا لكل الأعضاء، ويبقى من نشرها ومتى في سجل التدقيق.»
  - else: card 15/1.9 muted «[المنشور الآن: «…». ]أنت ضامن هذه الحالة، فينشر قصتها عضو آخر في اللجنة.»
- CONTEXT (below on phone): card «قبل أن تنشر» (display semibold 19) + 4 checks lu (check 15 accent + 15/1.8 muted); preview: 14 faint «هكذا تظهر في المكتملة» + card (month · gold «مكتملة»; title display semibold 21; story 15/1.9 muted).
- Published screen: 56 chip check; h1 «نُشرت القصة»; «يقرؤها الآن كل عضو في المكتملة. إن لاحظت شيئًا بعد النشر، افتحها وعدّلها.»; primary «اقرأها كما تظهر» → /cases/:id; secondary lg «إلى اللجنة».
- errors: missing «لا قصة لهذه الحالة بعد»/«تظهر هنا حين يرسل الضامن تقرير الأثر.»/«إلى اللجنة»; error «لم تصلنا القصة»/«تأكّد من اتصالك، ثم جرّب مرة ثانية.»/«جرّب مرة ثانية»; skeleton h160 + h240 sr «نفتح القصة».

## Bank account (in /me) vu + form hu (10046)
- GET users/me/bank-account → {details{bankName, accountHolder, accountNumber, iban}|null, banks[] (list of bank names)}. Save: PATCH users/me/bank-account {bankName, accountHolder, accountNumber, iban|null} (brief said PUT).
- Card (as px22 py20 gap16): row h2 display semibold 19 emph «حسابك المصرفي» + text button «غيّره» (aria «غيّر حسابك المصرفي") when has details & not editing.
  - error: 15 muted «لم تصلنا بيانات حسابك.» + text «جرّب مرة ثانية».
  - no details: 15/1.8 muted «بدونه لا يستطيع الأعضاء المساهمة بتحويل مصرفي.» + form.
  - details: dl gap12: «المصرف», «صاحب الحساب», «رقم الحساب» (figure), «الآيبان» (figure) — dt 13 faint, dd 16/1.6 ink (medium | figure). Incomplete (missing bank/holder) → li waiting «أكمل اسم المصرف وصاحب الحساب، ليصل التحويل دون خطأ.»
  - loading: two h44 skeleton fields sr «نفتح بيانات حسابك».
  - footer 13/1.7 faint lock «يُحفظ مشفّرًا، ويظهر للأعضاء حين تكون حالتك مفتوحة للمساهمة.»
- Form gap16: select «اسم المصرف» (placeholder option «اختر المصرف», banks…, «أخرى»); if «أخرى» → field «اكتب اسم المصرف» max80; «اسم صاحب الحساب كما هو في المصرف» max100; «رقم الحساب» ltr numeric max40 figure (Arabic digits → western); «الآيبان (إن وُجد)» ltr uppercase max44 figure helper «اتركه فارغًا إن لم يعطك المصرف واحدًا.». Validation: «اختر المصرف.»; «اكتب اسم المصرف.» (<2); «اكتب الاسم كما هو في المصرف.» (<3); number /^\d{5,30}$/ (spaces/dashes stripped) «اكتب رقم الحساب كاملًا، أرقامًا فقط.»; iban /^[A-Z]{2}\d{2}[A-Z0-9]{11,30}$/ «الآيبان الليبي يبدأ بـ LY وبعده 23 رقمًا.»; server 400 with iban → «في هذا الآيبان رقم غير صحيح. راجعه حرفًا حرفًا.»; errors «ما قدرنا نحفظ الحساب — جرّب مرة ثانية.» / offline «لست متصلًا الآن. ما كتبته باقٍ هنا.». Buttons primary «احفظ الحساب» + text «رجوع» (when editing existing). If existing: 13/1.7 faint «تصل للجنة رسالة بأن بيانات حسابك تغيّرت، حمايةً لك وللمساهمين.»

## /guarantor data Tu (10342)
- Guarantor case status chips yu: SUBMITTED «وصلت للجنة» quiet; UNDER_REVIEW «تراجعها اللجنة» quiet; APPROVED «في الطابور» tint; FOCUS «حالة التركيز» solid; DELIVERING «اكتمل الجمع» gold; RESOLVED «سُلّمت · موثّقة» tint; CLOSED «مكتملة» gold; REJECTED «لم تُقبل» quiet. NETWORK+APPROVED → «على لوحة الشبكة» tint.
- Sort order bu: FOCUS, DELIVERING, RESOLVED, APPROVED, UNDER_REVIEW, SUBMITTED.
- Loads: GET cases filtered guarantorUsername === me; NETWORK+APPROVED → GET cases/{id}/offers (excluding WITHDRAWN); APPROVED/FOCUS/DELIVERING/RESOLVED non-network → GET cases/{id}/contributions.
- Bulk confirm dialog Du: «وصلتك كلها؟» / «تؤكّد استلام ${W(n, مساهمة two «مساهمتين»)}[، مجموعها ${vs} د.ل]. لا يمكن التراجع عن التأكيد.» / primary «نعم، وصلتني كلها» + text «رجوع».
- Contribution list Ou: RECORDED first then newest; shows all RECORDED + first 3 confirmed (Su=3) unless expanded.
- Ou contributions section (aria «المساهمات»): header min-h44: h2 display semibold 17 emph «بانتظار تأكيدك» (if any RECORDED) | «المساهمات» + 14 faint «${confirmable} من ${total}» | W(total, مساهمة); text «أكّد الكل» (when >1 confirmable) → Du. none pending: 15/1.8 muted «لا شيء ينتظرك. كل ما وصلك أكّدته.» Rows Jl with state RECORDED → open|blocked (blocked note «مساهمتك أنت — ${_s(confirmer)}.»), else confirmed (label «أكّدتها اللجنة» | «أكّدتها»). «أظهر كل ما أُكّد (n)» text button when >3 confirmed hidden. Footer 13/1.9 faint lock «الأسماء والمبالغ هنا لتطابق ما وصلك. تراها اللجنة والمدقّق والإدارة للتحقّق فقط، ولا تظهر في السجل.»
- Contribution row fields: id, method, amount, confirmedAmount, items[], status RECORDED|CONFIRMED.., viewerCanConfirm, confirmer, contributorFullName|Username, createdAt, referenceCode.
- Offers section ku (network approved): is «من يقدر يعاون» note W(n, عرض); none: 15/1.8 muted «لا عروض بعد. نخبرك حين يقدر أحد يعاون.»; rows (bg-paper border rule rounded-row px16 py16 gap12): name 15 semibold + 13 faint xs(createdAt) + WA «تواصل» (aria «تواصل مع ${name} على واتساب»); offerText 15/1.9 muted. Footer lock 13 faint «العروض تصلك وحدك. أنت من يربط بينهم وبين أهل الحالة، إن رأيت ذلك مناسبًا.»; secondary «وصلت المعرفة لأهلها» → delivery + 13 faint «حين تُقضى الحاجة، اكتب كيف.» Offer fields: id, memberFullName|Username, memberPhone, offerText, createdAt, status.
- Case block Au: chips [wu status][lock «فكّ رقبة»][category]; h2 display semibold 22/1.45 clamp3.
  - DELIVERING|RESOLVED: card px22 py20 gap20: chips; centered col: Seal 150 filled 7 (non-network) aria «السنبلة مكتملة: 7 من 7 حبّات»; title; DELIVERING «اكتملت السنبلة: ${vs(confirmed)} د.ل بين يديك. أوصلها لأهلها، ثم اكتب كيف.» + 13 faint «مضى الموعد. تعود المساهمات لحالاتك حين ترسل التقرير.» | «يُوثَّق التسليم قبل ${d month}.»; RESOLVED «وُثّق التسليم. بقي أن تكتب ماذا تغيّر لأهل الحالة، وبه تكتمل.»; primary «اكتب تقرير التسليم» | «اكتب تقرير الأثر».
  - else: card px22 py20 gap16: chips; if FOCUS or (APPROVED with contributions): row gap20 Sunbula w76 + [title; 14/1.7 muted «جمعنا ${Ei}[ من ${target}] · ساهم ${n}[ من ${members}]»]; else title only; quiet chips «${W(c, مساهمة)} بانتظارك», ji(monthsActive).
  - link «عدّل الحالة» (15 medium accent underline) → /cases/:id/edit.
  - contributions Ou (if any and not RESOLVED-all-confirmed) | FOCUS empty Qo «لا شيء ينتظرك»/«نخبرك حين تصل مساهمة جديدة لهذه الحالة.»; network offers ku.
- Role card Nu «دورك كضامن» (display semibold 19): numbered steps (28 circle; current inset 2 accent semibold; others inset 1.5 edge muted) title 15 + 13 faint: financial ju: «أكّد المساهمات»/«كل ما يصلك، يومًا بيوم» · «اكتمل الجمع»/«وحده، حين يبلغ المؤكَّد المطلوب» · «تقرير التسليم»/«خلال 14 يومًا من الاكتمال» · «تقرير الأثر»/«ماذا تغيّر لأهل الحالة». network Mu: «اقرأ العروض»/«تصلك وحدك، وأنت تختار من يناسب» · «اربط بينهم»/«برضا أهل الحالة» · «تقرير التسليم»/«حين تُقضى الحاجة» · «تقرير الأثر»/«ماذا تغيّر لأهل الحالة». current from first active case: FOCUS 0, DELIVERING 2, RESOLVED 3, else -1.

## /guarantor Pu (10725)
- Shell active guarantees, back {to /me, title «ضماناتي»} (phone shows back header + tab bar with «دائرتي» active).
- Main: error-with-data notice «ما قدرنا نحدّث الصفحة — نعرض آخر ما وصلنا.» (kind offline if offline); loading skeleton h190 card + 2×h76 rows sr «نحمّل ضماناتك»; error Qo «لم تصلنا الصفحة» / online «الخلل عندنا لا عندك. كل ما أكّدته محفوظ كما هو.» | «حين يعود الاتصال نفتحها لك.» / «جرّب مرة ثانية»; active case blocks Au (sorted); empty Qo «لا حالة بين يديك الآن» (has past) | «لم تضمن حالة بعد» / «تعرف أهل حالة محتاجة؟ اطرحها، وتكون أنت ضامنها.» / «اطرح حالة».
- CONTEXT (below): role card Nu; bank card vu (unless all network); past cases card «حالات ضمنتها سابقًا» (rows min-h44: title 15 clamp2 + status chip) → /cases/:id.

## Reports shared (zu guard): GET cases/{id}; if not my case or not allowed → redirect /guarantor. Loading: back title, skeleton h36 w160 + h300 card sr «نفتح التقرير»; failed Qo «لم تصلنا الصفحة»/«تأكّد من اتصالك. إن كتبت مسودّة فهي محفوظة على جهازك.»/«جرّب مرة ثانية».
- Failure Ru: offline «لست متصلًا الآن. ما كتبته محفوظ على هذا الجهاز — أرسله حين يعود الاتصال.»; server «ما قدرنا نرسل التقرير — جرّب مرة ثانية. ما كتبته محفوظ على هذا الجهاز.»; stale (400/403) «تغيّرت حالة هذا التقرير. ارجع إلى ضماناتي وتأكّد.»
- Save row Bu: [submit] + text «احفظه مسودّة» + 13 faint status «حُفظت المسودّة على هذا الجهاز» | «هذا الجهاز لا يسمح بحفظ المسودّة».
- Notes validation Vu (<10) «اكتب سطرًا على الأقل، ولو مختصرًا.»
- Due chip Uu: overdue «مضى الموعد — أرسله لتعود المساهمات لحالاتك» (clay-ink, inset clay); 0 days «اليوم آخر موعد للتقرير»; else «أمامك ${W(d, يوم)} من 14 — على مهلك» (bg-panel muted); capsule px16 py10 14 calendar icon.

## /guarantor/cases/:id/delivery Wu (allowed: DELIVERING, presumably + network APPROVED)
- Shell hideTabs back {/guarantor, «تقرير التسليم»}. Draft delivery:{caseId} {notes, deliveredOn: today, receiptNumber}.
- Main: row chip (network tint «حالة شبكة» | gold «اكتمل الجمع») + 15 muted «${title}[ · ${vs(confirmed)} د.ل]»; due chip (phone); form gap20: textarea «ماذا سلّمت؟» | «كيف قُضيت الحاجة؟» max3000 helper «بكلماتك: لمن وصلت، وكيف، وما بقي إن بقي شيء.» | «بكلماتك: من ساعد، وماذا جرى، وما بقي إن بقي شيء.»; date «تاريخ التسليم» | «متى؟» max today; field «رقم الإيصال (إن وُجد)» max60 helper «كلمتك تكفي — لا صور لأهل الحالة أبدًا.»; Bu with primary «أرسل تقرير التسليم».
- POST cases/{id}/delivery-report {notes, deliveredOn, receiptNumber?} → /guarantor.
- CONTEXT below: card «من يقرأ هذا التقرير؟» + «اللجنة والمدقّق والإدارة فقط. يظهر في السجل سطرًا واحدًا: «تقرير تسليم · موثّقة»، بلا تفاصيل.»; Ayah Hr (النساء 58).

## /guarantor/cases/:id/outcome Z (allowed: RESOLVED)
- Header row: chip «سُلّمت · موثّقة» + 15 muted title.
- Textarea «ماذا تغيّر لأهل الحالة؟» max Iu, helper «اكتب ما تغيّر في حياتهم، لا ما دفعناه. لا أسماء ولا أماكن دقيقة.»
- Preview section (aria «معاينة»): 14 faint «هكذا تظهر في أرشيف المكتملة»; card px20 py18 gap8: row [13 faint Oi(yyyy-mm)[ · W(months, شهر)]] + gold chip «مكتملة»; display semibold 21/1.45 title; 15/1.9 notes or faint placeholder «ما تكتبه يظهر هنا.»; 13 faint «مرجع الإثبات: <bdi figure>code</bdi>».
- Bu with give button «أتممنا الحالة» + 13 faint «تراجعه اللجنة قبل نشره في الأرشيف.»
- POST cases/{id}/outcome-report {notes} → /cases/:id/complete.

## /cases/:id/complete Ju (ceremony; redirects /home unless status CLOSED)
- main surface-green completion, min-h-dvh centered gap28 px22, safe-area top max(…,40) bottom max(…,28).
- loading sr «نفتح الصفحة»; failed 16 «لم تصلنا الصفحة.» + button «جرّب مرة ثانية».
- Sunbula size 236 (phone) filled 7 grow. Block rise-in delay 900ms: 15 muted «اكتملت الحالة»; h1 display medium 38/1.5 emph «بفضل الله ثم بوحدتكم»; 16/1.9 muted «${title}. وصلت الأمانة لأهلها، وكتب الضامن ما تغيّر.»
- dl stats qu (dt 13 faint, dd 17 medium): «المدّة» W(months, شهر) · «ساهم» W(n, عضو?=So) · «مرجع الإثبات» bdi figure.
- Ayah Lr size 18. Buttons column gap12: primary «اقرأ القصة» (if outcomeStory → /cases/:id) else «إلى الأرشيف» (→ /cases/done); secondary lg «العودة للرئيسية».

## My contributions Zu (in /me, id=contributions)
- GET contributions/me. card px22 py20 gap16. h2 display semibold 19 emph «مساهماتي».
- loading skeleton h24(96px) sr «نحمّل مساهماتك»; error 15 muted «لم تصلنا مساهماتك. هي محفوظة كما هي.» + text «جرّب مرة ثانية».
- empty: 16 semibold «لم تزرع حبّتك الأولى بعد»; 15/1.8 muted «حين تساهم في حالة التركيز، تظهر مساهمتك هنا.»; secondary «اذهب لحالة التركيز» → /home.
- rows (first 5, Yu): grain $o size14 (pale unless confirmed); 15 semibold clamp2 caseSummary; 13 faint «${method label} · ${xs(createdAt)}[ · bdi refCode]»; 13 status Xu: confirmed → «أكّدتها اللجنة» | «أكّدها الضامن» (accent), else _s(confirmer) (muted); trailing amount «${vs} د.ل» 16 figure medium, or IN_KIND items joined «، » 14 muted.
- text «أظهرها كلها (n)»; footer 13/1.8 faint gs (privacy line — see contribution sheet).
- Fields: id, method, amount, confirmedAmount, items, isConfirmed, confirmer, caseSummary, createdAt, referenceCode.

## /me ed («دائرتي», Xo active me)
- GET cases → filter guarantorUsername === me; count of APPROVED|FOCUS|DELIVERING|RESOLVED = f.
- Header row gap16: avatar 64 circle bg chip-bg-solid display bold 24 initial (username[0].toUpperCase()); display bold 24 username; 14 faint «عضو منذ ${Oi(yyyy-mm)}»; chips tu(under_review) «عضو», if f «ضامن — حالة واحدة» | «ضامن — ${f} حالات», COMMITTEE/ADMIN tu(focus) «عضو لجنة».
- Charter band: bg ayah-panel border-y-2 gold px24 py20: Amiri bold 18 emph «الميثاق» + 12 faint «قبلته في <ltr>yyyy-mm-dd</ltr>»; outline button «اقرأ الميثاق» (min-h46 px20 14 semibold, border 1.5 secondary).
- Zu contributions.
- Menu card (rows px24 py16, 14 semibold, icons 18 stroke 1.8, chevron 16 left «M15 6l-6 6 6 6»):
  - bell «التنبيهات» [+ 12 faint «${n} غير مقروءة»] → /notifications
  - (if guarantor of any case) bookmark-check «ضماناتي» → /guarantor  [icon M6 3h12v18l-6-4-6 4z + M9 10l2 2 4-4]
  - (COMMITTEE|ADMIN) shield «اللجنة — المراجعة والتقييم» → /committee [M12 3l8 4v5c0 5-3.5 8-8 9-4.5-1-8-4-8-9V7z]
  - (ADMIN) user-plus «الإدارة — الدعوات والأعضاء» → /admin
  - moon «المظهر الداكن» + switch Ac (checked = dark) [M12 3a9 9 0 1 0 9 9c0-.46-.03-.92-.08-1.36A5.5 5.5 0 0 1 12 3z]
  - «تسجيل الخروج» (text-secondary, no icon) → logout.
- Charter sheet Xa: Amiri bold 20 «الميثاق»; 14 faint Ni({version, month}); 17/1.95 «أتعهد بصفتي عضوًا في دائرة إنفاق:»; Pi (charter list); secondary full min-h50 «تمام».
- No user → skeleton h160.

## Push settings td (context of /notifications)
- card p20 gap10: 14 semibold «التنبيهات على هذا الجهاز»
  - on: «مفعّلة — تصلك هنا ولو كان التطبيق مغلقًا.» + tertiary «أوقفها على هذا الجهاز»
  - off: «نخبرك حين يؤكّد الضامن مساهمتك أو تُفتح حالة جديدة — مرّات قليلة، بلا إزعاج.» + secondary «فعّلها»
  - denied: «التنبيهات محجوبة من إعدادات المتصفح لهذا الموقع — يمكنك السماح بها من هناك متى شئت. وتبقى كلها في هذه الصفحة.»
  - unsupported: iOS «على الآيفون: أضف إنفاق إلى الشاشة الرئيسية أولًا (زر المشاركة ← «إضافة إلى الشاشة الرئيسية»)، ثم افتحه من هناك وفعّل التنبيهات.» | «التنبيهات الفورية غير متاحة في هذا المتصفح — تبقى كلها في هذه الصفحة.»
  - error 12 danger «ما قدرنا نحفظ التغيير — جرّب مرة ثانية.»

## /notifications nd
- GET notifications/me; tap → POST notifications/{id}/read (if unread) then navigate to n.path; «read all» POST notifications/me/read-all. (writes → blocked by guard during capture)
- h1 display bold 24 emph «التنبيهات» …
  - 14 faint «ما يخصّك من حركة الدائرة — بلا ضجيج.»; if unread: text button min-h44 14 emph medium «علّم الكل كمقروء».
  - loading 3×h76 skeleton cards; empty Qo «لا تنبيهات بعد» / «حين تتحرّك حالة تخصّك — تأكيد مساهمة، أو حالة تركيز جديدة — يصلك التنبيه هنا.»
  - rows gap10: button card px20 py16 gap12 (unread bg-surface border card-border; read bg-background border divider): dot 8 (emph if unread) mt8; title 14 (unread semibold primary + sr « — غير مقروء"; read secondary) + 12 faint ki(createdAt) nowrap; body 14 secondary relaxed.
  - Notification fields: id, title, body, path, readAt, createdAt.
  - context: td push settings card.

## /complete-profile rd (Qr auth layout panel ayah)
- guards: loading → ti splash; no user → /; profileComplete → Ar(user).
- h1 display semibold 30/1.35 emph «أكمل بياناتك»; 16/1.95 muted «مرة واحدة فقط — صار كل أعضاء الدائرة يسجّلون بأسمائهم وأرقامهم.»; error li «ما قدرنا نحفظ بياناتك — راجعها وجرّب مرة ثانية.»
- form gap22: wi profile fields (same as register step: fullNameAr, phone, address; validation Ki) gap18; primary xl full «احفظ ونستمر».
- PUT users/me/profile {fullNameAr, phone: Gi(phone), address} → refresh → Ar(user).

## /admin vd (ADMIN only; shell active me)
- context card «عن الدعوات»: «الانضمام بدعوة فقط. كل رابط لشخص واحد، ويصلح 7 أيام من إنشائه.» / «يظهر الرابط مرة واحدة عند إنشائه؛ لا يُحفظ إلا بصمته المشفّرة، فلا يمكن عرضه لاحقًا. إن ضاع، أنشئ رابطًا جديدًا.»
- h1 display bold 24 emph «الإدارة» + 14 faint «الدعوات وأعضاء الدائرة وأدوارهم.»
- Invite card: h2 «ادعُ عضوًا جديدًا»; idle: 14 «رابط لمرة واحدة، صالح 7 أيام. أرسله لمن تثق به مباشرة.» + error «ما قدرنا ننشئ رابط الدعوة — جرّب مرة ثانية.» + primary «أنشئ رابط دعوة» (POST invites → {token, expiresAt}); ready: «جاهز — صالح حتى ${ki} . انسخه أو أرسله الآن؛ لن يظهر مرة أخرى.» + ltr url box + WA link «أرسل عبر واتساب» (text «السلام عليكم، هذه دعوتك للانضمام إلى دائرة إنفاق:\n${url}\nالرابط لمرة واحدة وصالح 7 أيام.») + secondary «انسخ الرابط»/«نُسخ الرابط» + tertiary «رابط آخر».
- Invites section h2 «الدعوات»: loading h64 skeleton; empty «لا دعوات بعد.» …
- Sheets (Xa, title id admin-sheet-title; od: display bold 20 title, body 16 secondary, error, buttons [tertiary «رجوع», primary confirm]):
  - Roles ud: «أدوار ${name}» + 14 faint «كل حساب عضو في الدائرة. في اللجنة الآن ${n} من 5، ولا تقلّ عن 3.»; rows min-h64 switch: «اللجنة»/«تراجع الحالات وتقرّر فيها.», «المدقّق»/«لا يكون في اللجنة ولا في الإدارة.», «الإدارة»/«الدعوات والأعضاء.» (AUDITOR exclusive with COMMITTEE/ADMIN → disabled); buttons «إلغاء» / «راجع التغيير». Confirm: «يُضاف إلى X.» / «يُزال من X.» + «يسري التغيير فورًا.»[ « تبقى تقييماته وموافقاته السابقة في السجلّ كما هي.»] confirm «أكّد التغيير». PATCH users/{id}/roles {roles:[MEMBER,…]}.
  - Password reset dd: «رابط كلمة سرّ جديدة لـ${name}» / «رابط لمرة واحدة، صالح 24 ساعة. يضع به العضو كلمة سرّ جديدة.» / «عند استخدامه تُغلق كل جلساته على كل الأجهزة. أي رابط سابق له لم يُستخدم يتوقف الآن.» confirm «أنشئ الرابط» (POST users/{id}/password-reset → {token, expiresAt}); ready «الرابط جاهز» / «صالح حتى ${ki}. أرسله الآن؛ لن يظهر مرة أخرى.» + url + WA «أرسل له عبر واتساب»|«أرسل عبر واتساب» (text «السلام عليكم ${name}، هذا رابط لتعيين كلمة سرّ جديدة لحسابك في إنفاق:\n${url}\nاسم المستخدم: ${username}\nالرابط لمرة واحدة وصالح 24 ساعة.») + «انسخ الرابط» + tertiary «تمّ».
  - Status pd (PATCH users/{id}/status): PAUSED «إيقاف ${n} مؤقتًا» / «يخرج من كل أجهزته فورًا، ولا يستطيع الدخول حتى تعيد تفعيله.» «لا يُحذف شيء من سجلّه.» / «أوقفه مؤقتًا»; LEFT «إخراج ${n} من الدائرة» / «يخرج من كل أجهزته فورًا، ولا يستطيع الدخول.» «يبقى سجلّه ومساهماته كما هي، ويمكنك إعادة تفعيله لاحقًا.» / «أخرجه من الدائرة»; ACTIVE «إعادة تفعيل ${n}» / «يستطيع الدخول من جديد بكلمة سرّه، بأدواره السابقة نفسها.» / «أعد تفعيله»; + «أدواره (${roles، }) تبقى مسجّلة لكنه لا يمارسها وهو غير نشط.»
  - Cancel invite md: «إلغاء الدعوة» / «يتوقف الرابط فورًا. إن كنت أرسلته لأحد، أخبره أنه لم يعد صالحًا.» / «ألغِ الدعوة». DELETE invites/{id}.
- Role labels hd: ADMIN «إدارة», COMMITTEE «لجنة», AUDITOR «مدقّق», MEMBER «عضو»; status gd: PAUSED «موقوف مؤقتًا», LEFT «غادر الدائرة». Row action button _d min-h44 px12 14 medium emph.
- Invites list: «بانتظار الاستخدام (n)» rows: «سارية حتى ${ki}» / «أُنشئت ${ki}» + _d «ألغِ»; used/past rows: «استُخدمت — ${usedByName}» | «أُلغيت» | «انتهت صلاحيتها» + «أُنشئت ${ki}».
- Members h2 «الأعضاء (n)»; skeleton h96; rows py14 gap6 border-b: name 16 semibold + role chips (chip bg, 12, px10 py2) + status chip (ayah panel); 14 secondary ltr «@username», WA phone link (emph underline), address; 12 faint «انضم ${ki} · » + «قبِل الميثاق ${ki}» | «لم يقبل الميثاق بعد» | «لم يُكمل بياناته بعد»; actions ACTIVE: «الأدوار», «رابط كلمة سرّ جديدة», (not self) «إيقاف مؤقت», «إخراج من الدائرة»; inactive: «إعادة تفعيل" [+ PAUSED «إخراج من الدائرة»].
- API: GET invites, GET users, POST invites, DELETE invites/{id}, PATCH users/{id}/roles, PATCH users/{id}/status, POST users/{id}/password-reset.

## /reset/:token Q (Qr panel tagline)
- GET auth/password-reset/{token} → {name?, username} | invalid.
- checking: skeleton h160. invalid: h1 «الرابط لم يعد صالحًا» + 16 muted «رابط تغيير كلمة السرّ يُستخدم مرة واحدة ويصلح 24 ساعة. اطلب رابطًا جديدًا من الإدارة.» + secondary «إلى تسجيل الدخول».
- form: h1 «كلمة سرّ جديدة» + 14 muted «${name} — اسم المستخدم: <ltr>username</ltr>»; fields «كلمة السرّ الجديدة» (min 10 yd: «عشرة أحرف على الأقل»), «أعد كتابتها» («لا تطابق كلمة السرّ أعلاه»); 14 faint «بعد الحفظ تُغلق كل جلساتك على كل الأجهزة، وتدخل من جديد.»; errors 429 «محاولات كثيرة متتالية — انتظر دقيقة ثم جرّب مرة ثانية.» else «ما قدرنا نحفظ كلمة السرّ — جرّب مرة ثانية.»; primary xl «احفظ كلمة السرّ». POST auth/password-reset/{token} {password}.
- done: «تم تغيير كلمة السرّ» / «ادخل الآن بكلمة السرّ الجديدة.» / primary «تسجيل الدخول» → /login.

## Guards (end of bundle)
- Td (/charter): loading splash; no user → /; !profileComplete → /complete-profile; needsCharterAcceptance ? render : → /onboarding.
- Ed (/admin): Ar(user) must be /home and roles ADMIN, else redirect.
