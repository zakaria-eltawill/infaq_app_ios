# Infaq — Screens (phone, RTL)

Every string below is copied character-for-character from the production bundle (`tools/discovery/bundle/app.js`,
line refs in brackets). `${…}` marks interpolation; «…» are part of the copy. Screenshots: `tools/discovery/screens/<route>/`.
Sizes are pt (= CSS px); "16/1.9" = font-size 16, line-height 1.9. Colour names are tokens from `DESIGN_SPEC.md`.
Notation: **display** = Thmanyah Serif Display, body text is Thmanyah Sans unless stated, figures Noto Sans Arabic.

Shared building blocks and helpers are defined once in §0 and referenced by name afterwards.

---

## 0. Shared components & helpers

### 0.1 App shell (`Xo`, 3699)
- **Root header** (no back): px20, pt max(safe,6), pb10; leading = logo button (symbol h30 + «إنفاق» wordmark 22, emph) → `/home`, a11y «الرئيسية»; trailing = bell button 44×44, rounded-button, border rule, bg paper (chip while on `/notifications`), accent bell 20; unread dot 8×8 accent with 2pt paper ring at top-8/end-8. a11y «التنبيهات — ${n} غير مقروءة» | «التنبيهات».
- **Back header**: px12, pt max(safe,6), pb4, gap8: 44pt back button (accent chevron, points right in RTL) a11y «رجوع»; title display semibold 22 emph; optional note at end 14 faint tabular.
- **Tab bar** (unless `hideTabs`): fixed bottom, bg paper, top border rule, px6 pt8 pb max(safe,8). Items: «الرئيسية» (house) · «الحالات» (cases) · «السجل» (receipt) · «اللجنة» (shield, COMMITTEE/ADMIN only) · «دائرتي» (person). Item: flex-1, min-h56, column gap4, label 13; active = accent semibold with 56×30 chip-coloured pill behind the 21pt icon; inactive = faint medium. Press scale .96. `/guarantor` highlights «دائرتي».
- **Main**: px20, pt4, gap16; bottom padding 96+safe (with tabs) or max(safe,32). Page enters with *page-in*. The "context" column (desktop sidebar) is stacked **below** the main column on phone, gap14.
- Unread count: `GET notifications/me/unread-count` every 60 s, on app focus and on `infaq:notifications-changed`.

### 0.2 Auth layout (`Qr`, 819) and phone auth header (`Zr`, 815)
Header: logo h30 + wordmark 22 emph, px24, pt max(safe,8), pb4. Main px24 pt16 pb max(safe,32); column gap22.
(The desktop side panel with «بذرة واحدة، مكان واحد.» / «دائرة خاصة للعائلة والأصدقاء — بالدعوة فقط.» is **not** shown on phone.)

### 0.3 Splash (`ti`, 887)
Full-screen surface-green; big lockup (symbol 128, «إنفاق» 79, «INFAQ» 19 LTR tracking .35em spine-muted); three 8pt dots (ink, opacity .9/.5/.25, *splash-dot*), mt24 gap28 pb80. a11y «إنفاق — جارٍ التحميل».

### 0.4 Buttons (`R`, 962)
rounded-button, semibold, gap10, press scale .97 (120 ms).
| Variant | Size | Colours |
|---|---|---|
| give | xl min-h56, px28, 16 | gold / on-gold, pressed gold-press |
| primary | lg min-h52 (xl 56), px28, 16 | solid / on-solid, pressed solid-press |
| secondary | md min-h48, px20, 15 | 1.5 border accent, text accent |
| tertiary | px20, 15 | text accent |
| text | min-w44, px8, 15 | accent, underline (edge, offset 6) |
| emergency | px20, 15 | 1.5 border clay, text clay-ink |
Disabled: disabled-bg / disabled-ink, inset 1 disabled-rule. Loading: three 7pt dots pulsing (0/160/320 ms), a11y «جارٍ الحفظ».

### 0.5 Inline notice (`li`, 1022)
rounded-row, px16 py12, gap12, 14/1.7, 19pt icon. error = clay-wash / clay-ink / inset 1 clay (refresh icon); offline = panel / ink (wifi-off); waiting = panel / ink (clock).

### 0.6 Fields
- Text field `z`: label semibold 15 ink; box rounded-field min-h52 ps16 pe6 gap10, bg field, border edge; focus border accent + inset 1 accent; error border clay + inset 1 clay; input 16, placeholder faint; suffix 14 faint; error 13/1.4 clay-ink (role alert); helper 13/1.4 faint.
- Textarea `Ci`: min-h110, px16 py12, 16/1.85. Select `Si`: chevron 18 muted at end. Date `nc`: shows «d month YYYY» 16 tabular + calendar 19 muted.
- Password eye `xi`: 44×44 muted, a11y «أظهر كلمة السرّ» / «أخفِ كلمة السرّ».
- Switch `Ac`: track 52×30 capsule; on = solid, off = inset 1.5 edge; knob 22 (paper on / edge off), 180 ms.
- Radio card `kc`, toggle card `Mc`, category chips, items editor — see the screens that use them.

### 0.7 Sheet / dialog (`Xa`, 2960)
Sheet: bottom, bg raised, top radius 26, max-h 88%, scrolls; px24 pb max(safe,32) gap20; sticky grabber 44×5 edge @60% (pt12 pb10); *sheet-up*. Drag down > 120 pt or velocity > .5 closes (220 ms `cubic-bezier(.32,.72,0,1)`); upward drag rubber-bands. Scrim tap closes. Dialog: centered, max-w460, radius 22, *lift-lg*, px24 py26 gap14, *modal-in*, no grabber.

### 0.8 Chips (`G`, 3876)
Capsule px12 py7, 13 medium, gap6. tint = chip/chip-ink; solid = solid/on-solid; quiet = muted + inset 1 edge; lock = clay-ink + inset 1 clay (+ lock icon); gold = gold/on-gold.

### 0.9 Empty state (`Qo`)
Card (paper, border rule, radius 16, shadow) px24 py44 gap14 centred: 64×80 single grain outline (grain-empty 2) on a 3pt stem; heading display semibold 22/1.4 emph; body 15/1.9 muted max-w320; optional secondary button.

### 0.10 Sunbula / Seal / grain (`sa`, `ca`, `la`, `$o`)
See DESIGN_SPEC §5. Label `ss(n)` = «${n} من 7 حبّات» (n integer or one decimal). Full: «السنبلة مكتملة: 7 من 7 حبّات». Fill = percentFunded/100 × 7.

### 0.11 Ayah frame (`Mr`, 589)
bg ayah-bg, 2pt gold top & bottom borders, px22 pt22 pb16 gap10; Amiri centred, line-height 2.05, ink, 16/17/18; caption 13 faint tabular («سورة · آية»). Verses used: البقرة 261, 271, 273, 262, 267, 274; النساء 58; الشورى 38; البلد 17, 11–16; الإسراء 26; سبأ 39 (exact text in bundle lines 713–760).

### 0.12 Stepper (`Ir`) and pager dots (`ei`)
Stepper: flex gap8; each step = 3pt bar (accent if done/current, else edge @45%) + label 13 «n · label» (current semibold accent, others faint); with > 4 steps only numbers show on narrow widths. Pager: active pill 26×8 accent, others 8×8 edge @50%, gap6, a11y «الشاشة n من t».

### 0.13 Formatting
- Money `vs`: Western digits with thousands commas, 0 or 2 decimals, + « د.ل». Amount `Ei` rounds.
- Month `Oi("YYYY-MM")` → «<month> YYYY». Date `ki` → «d <month>». Relative `xs`: «اليوم», «أمس», «قبل يومين», «قبل ${n} أيام» (≤10), else «d month».
- `ds(days)`: «اليوم» | W(d, يوم) (<14) | W(weeks, أسبوع) (<60) | W(months, شهر). `fs(days)`: «اليوم» | «منذ ${W(d, يوم/يومين)}».
- Month ordinal `ji(n)` → «الشهر الأول … الشهر الثاني عشر». Queue ordinal `B(n)` → «الأولى … العاشرة» else «رقم n».
- Plurals `W(n, forms)` with Arabic plural rules: one → form without number; two → dual without number; few/many/other → «${n} ${form}». Forms: عضو («عضو واحد»، «عضوان» [acc. «عضوين»]، «أعضاء»، «عضوًا»، «عضو») · حركة · يوم («يوم واحد»، «يومان»، «أيام»، «يومًا») · شهر («شهر واحد»، «شهران»، «أشهر»، «شهرًا») · مساهمة · أسبوع · حالة (dual «حالتان» / «حالتين») · عرض · فرد («شخص واحد»، «فردين»، «أفراد»، «فردًا»).
- Case title `K(case)`: summary ≤ 60 chars → title = summary; else «شخص واحد — ${category}» / «عائلة من ${W(n, فرد)} — ${category}» / category; body = summary.
- Categories: علاج · دين · أسرة محتاجة · بلا دخل · بحث عن عمل · صحة نفسية · أخرى. Network chips: «يحتاج عملًا», «يحتاج طبيبًا».
- Methods: «تحويل مصرفي» (phone short «تحويل») · «نقدًا» · «عينًا».
- Confirmer line `_s`: «تُحتسب حين تؤكّدها اللجنة» | «تُحتسب حين يؤكّدها الضامن».
- Privacy line `gs`: «يظهر لك وللضامن، وللجنة والمدقّق والإدارة للتحقّق فقط — لا يُعلن في السجل أبدًا.»
- First name `fi`: first word, or first two when the first is عبد/أبو/ابو/أم/ام or the second is الدين/الله/الإسلام/الاسلام.

### 0.14 Shared error copy
Offline: «لست متصلًا الآن.» (+ « نعرض آخر ما وصلنا.» when cached). Refresh failed with data: «ما قدرنا نحدّث الصفحة — نعرض آخر ما وصلنا.» Page failed: «لم تصلنا الصفحة» + «حين يعود الاتصال نفتحها لك.» (offline) | «الخلل عندنا لا عندك. …» + «جرّب مرة ثانية».

---

## 1. Splash — (any route while the session loads)
Roles: all. API: `POST auth/refresh`, `GET users/me`. See §0.3. No strings besides the a11y label.

## 2. `/login` (`ra`, 2117)
- **Roles:** signed-out. **API:** `POST auth/login` → `GET users/me` → landing (NAVIGATION.md).
- **Tree:** auth layout → h1 «أهلًا بعودتك» (display semibold 32/1.35 emph) → p «الدفتر كما تركته.» (16/1.95 muted) → [error notice] → form gap22 { fields gap18: «اسم المستخدم» (placeholder «adam», LTR, right-aligned), «كلمة السرّ» (+ eye) } → primary xl full «ادخل» → footer gap4: «نسيت كلمة السرّ؟» (14 semibold) + «اطلب من مشرف الدائرة رابط إعادة التعيين — لا نستعمل البريد ولا الرسائل.» (13/1.7 faint).
- **Validation / errors:** empty field or 4xx → «اسم المستخدم أو كلمة السرّ غير صحيحة — جرّب مرة ثانية.»; 429 → «محاولات كثيرة متتالية — انتظر دقيقة ثم جرّب مرة ثانية.»; 403 "locked" → «محاولات كثيرة متتالية — انتظر ربع ساعة ثم جرّب مرة ثانية.»; other 403 → «هذا الحساب موقوف حاليًا — تواصل مع مشرف الدائرة.» Error clears on typing.
- **States:** idle, loading (button dots), error.

## 3. `/join/:token` (`yi`, 1184)
- **Roles:** signed-out. **API:** `GET invites/{token}`.
- **Loading:** skeletons — pill 44×224, row 48×80%, panel row 96.
- **Failed:** error notice «ما قدرنا نفتح الدعوة — جرّب مرة ثانية.» + primary xl «جرّب مرة ثانية».
- **Invalid** (72pt panel circle with broken-link icon 30; h1 display semibold 28/1.35; p 16/1.95 muted):
  - expired: «انتهت مدّة هذه الدعوة» / «الدعوات تعمل سبعة أيام فقط، حفاظًا على الدائرة. اطلب من ${first} رابطًا جديدًا — يصلك في دقيقة.» / WhatsApp link (secondary style, 52) «اطلب دعوة جديدة عبر واتساب» with text «السلام عليكم، انتهت مدّة دعوتي إلى دائرة إنفاق — هل ترسل لي رابطًا جديدًا؟»
  - used: «استُخدمت هذه الدعوة من قبل» / «كل دعوة تفتح الباب لشخص واحد. إن كان لك حساب، ادخل به. وإن لم يكن، اطلب من ${first} دعوة باسمك.» / primary lg «لديّ حساب — ادخل» → `/login`
  - revoked / unknown: «هذه الدعوة لم تعد صالحة» / «اطلب من مشرف الدائرة رابطًا جديدًا.» / WhatsApp link.
- **Valid:** inviter row (44 avatar chip/chip-ink initial; name 15 semibold; «مشرف الدائرة · أرسل لك هذه الدعوة» 13 faint) → h1 «دعاك ${first} إلى دائرة إنفاق» (32/1.35) → p «دائرة خاصة للعائلة والأصدقاء: نوحّد إنفاقنا الشهري في حالة واحدة تكتمل قبل أن تُفتح غيرها، ويوصلها ضامن يعرف أهلها — بستر وكرامة.» → three promises (gold grain 14×22 + title 16 semibold + body 14 muted): «حالة واحدة في كل مرة» / «تكتمل قبل أن تُفتح غيرها.» · «ضامن يعرف أهلها» / «يستلم ويوصل ويوثّق بيده.» · «ستر كامل» / «لا أسماء ولا مبالغ تُعلن — أبدًا.» → Ayah (البقرة 261) → primary xl full «انضم إلى الدائرة» → caption 13/1.7 faint «الانضمام بدعوة فقط — هذا الرابط يعمل مرة واحدة، وينتهي بعد 7 أيام.»

## 4. `/register/:token` (`Qi`, 1887) — steps in the URL hash `#1` `#2` `#3`
- **Roles:** signed-out with a valid invite (else → `/join/:token`). Stepper «خطوات الانضمام»: «حسابك» · «الميثاق» · «التعريف».
- **#1 حسابك:** h1 «أهلًا بك في الدائرة» (30) · p «حساب بسيط يحفظ مساهماتك لك وحدك.» · fields gap18:
  - «اسمك كما يعرفك أهل الدائرة» placeholder «آدم عبدالله», helper «يراه المشرف واللجنة، ولا يظهر لبقية الأعضاء إلا إن ضمنتَ حالة.»
  - «اسم المستخدم» placeholder «adam», LTR, helper «تدخل به فقط. لا بريد ولا رقم هاتف.»; rule `^[a-zA-Z0-9_]{3,32}$` → «ثلاثة أحرف أو أكثر: أحرف إنجليزية أو أرقام أو (_) فقط»; taken → «هذا الاسم مأخوذ — جرّب «⁦${u}_a⁩» أو «⁦${u}2⁩».» (availability `GET invites/{token}/username-available`, 400 ms debounce)
  - «كلمة السرّ» + eye + 4-bar meter: <10 «عشرة أحرف على الأقل»; ≥14 & 3 classes «كلمة سرّ قوية»; has digit «كلمة سرّ جيدة»; else «كلمة سرّ جيدة — أضف رقمًا لتصير أقوى.»
  - primary xl «التالي: الميثاق»; caption «بالدخول تقبل أن الدائرة خاصة، وأن ما تراه فيها أمانة.»
- **#2 الميثاق:** the charter screen (§6) with the stepper; after signing wait 900 ms → #3.
- **#3 التعريف:** h1 «أكمل بياناتك» · [error] · profile fields (§0 `wi`, without name):
  - «رقم الواتساب» (tel, LTR, default «+218 ») helper «مع رمز الدولة — الرقم الذي يصلك عليه الواتساب.»; rule `^\+[1-9]\d{7,14}$` after normalising → «اكتب رقم الواتساب كاملًا مع رمز الدولة — يبدأ بـ ‎+218 للأرقام الليبية.»
  - «عنوان السكن» placeholder «الحي، المدينة»; 5–300 chars → «اكتب عنوانك: الحي والمدينة على الأقل.»
  - note 13/1.7 faint «إن ضمنتَ حالة، يرى الأعضاء اسمك ورقم واتسابك للتواصل معك. عنوانك لا تراه إلا اللجنة والإدارة. رقمك وعنوانك محفوظان مشفّرين.»
  - primary xl «أنشئ حسابك». Errors: 409 → back to #1 with "taken"; 401 «رابط الدعوة انتهت صلاحيته أو استُخدم — اطلب رابطًا جديدًا من الإدارة.»; else «ما قدرنا ننشئ حسابك — راجع البيانات وجرّب مرة ثانية.»
- **API:** `POST auth/register/{token}` → `POST users/me/charter-acceptance` → `/onboarding`.

## 5. `/onboarding` (`va`, 2573) — 4 swipeable screens
- Header (auth header), pager dots, content, footer px24 pt44 pb max(safe,32) gap12: primary xl «التالي» (last «ابدأ») + text «تخطَّ» (hidden on last). Skip/finish → `/home`. Swipe threshold 80 pt or velocity .5; rubber band .2 at the ends; *page-next/prev*.
- h1 display semibold 30/1.35 emph (screen 2: 28).
1. Seal 220 (0 grains) · «الغاية: العمل الصالح» · 17/1.95 muted «لسنا جمعية ولا منصة تبرّعات — نحن عادة عائلية أُعطيت نظامًا. لا نقيس إلا شيئًا واحدًا: حالات اكتملت.»
2. «قواعدنا الثلاث — من كتاب الله» · list gap24 (number 15 faint + title display semibold 22 emph; desc 15 muted; Ayah 16): «نركّز، فلا نبعثر» / «حالة واحدة تكتمل قبل غيرها.» / الإسراء 26 · «نعطي من الطيّبات» / «لا نعطي إلا ما نرضاه لأنفسنا.» / البقرة 267 · «نستر، فلا نمنّ ولا نُحرج» / «العطاء مستور، والكرامة فوق كل شيء.» / البقرة 262
3. «رحلة الحالة» · «من أول كلمة يقولها الضامن، إلى آخر حبّة في السنبلة.» · five rows (Sunbula w40 filled 0/0/2/5/7, staggered reveal 240 + i·150 ms): «ضامن يعرف أهلها يطرحها» / «واحد منا يحمل أمانتها من أولها لآخرها.» · «اللجنة تراجع بسرّية» / «تفاصيل أهلها لا يراها إلا اللجنة.» · «تصبح حالة التركيز» / «حالة واحدة تملك الشاشة.» · «جمعنا يملأ السنبلة حبّةً حبّة» / «كل مساهمة حبّة، حتى تكتمل السبع.» · «يوصلها الضامن ويوثّق» / «ثم نفتح غيرها.»
4. «آداب الدائرة» · «أربع عادات صغيرة تحفظ ما بيننا.» · four rows (44 chip tile, accent icon 21): lock «ما تراه هنا أمانة» / «لا لقطات شاشة تُشارك، ولا أسماء تُذكر خارج الدائرة.» · phone «الضامن هو طريقك» / «لترتيب التسليم تواصل معه وحده — لا مع أهل الحالة.» · eye-off «إن عرفتَ أهل حالة، استرهم» / «لا تسأل، ولا تلمّح. الستر جزء من العطاء.» · bell «نذكّر ولا نُلحّ» / «تذكير واحد هادئ كل شهر. لا شيء أكثر.»

## 6. `/charter` (`ya`, 2695; screen `Hi`, 1746)
- **Roles:** signed-in, charter not yet accepted. **API:** `POST users/me/charter-acceptance {charterVersion}`.
- Tree: auth header → h1 «الميثاق» (30) + 14 faint «النسخة ${version} · ${month} · سبعة عهود، لكل عهد آية» → 17/1.95 muted «أتعهد بصفتي عضوًا في دائرة إنفاق:» → 7 pledges (gap26; ordinal display semibold 20 emph + «— » + text 17/1.9 ink; Ayah 17):
  أولًا «أن يكون عطائي لوجه الله، لا لثناءٍ ولا لذكر.» (البقرة 271) · ثانيًا «أن أستر ما أعلم من أحوال الناس، فلا أُفشي حالةً ولا اسمًا ولا مبلغًا.» (البقرة 273) · ثالثًا «ألّا أُتبع ما أنفقتُ منًّا ولا أذى، وألّا أسأل «من أخذ؟».» (البقرة 262) · رابعًا «أن أعطي من الطيّبات التي أرضاها لنفسي وأهلي.» (البقرة 267) · خامسًا «إن ضمنتُ حالةً، أن أحمل الأمانة كاملة: أستلم وأوصل وأوثّق في وقتها.» (النساء 58) · سادسًا «أن أقبل قرارات اللجنة وترتيب الطابور بصدرٍ رحب.» (الشورى 38) · سابعًا «أن أذكّر إخوتي بالخير برفق، بلا استعجالٍ ولا ضغط.» (البلد 17)
- Sticky bottom bar (bg, pt14, pb max(safe,10)): [error] + **hold-to-sign** + 13/1.7 faint «قرأت ${n} من 7 · ثانية وربع من الضغط».
- Hold button (`Ri`): locked until all 7 pledges scrolled past (bottom inset 130): disabled style + lock «أكمل القراءة حتى النهاية أولًا»; ready: 2pt accent border, paper, «اضغط مطوّلًا لتوقّع» (key icon); holding: hold-fill grows right→left over **1250 ms** linear, «واصل الضغط…»; release early → back in 200 ms; done: solid + check «وقّعتَ الميثاق», light haptic. a11y «اضغط مطوّلًا لتوقيع الميثاق». min-h60, radius 14.
- Error: «ما قدرنا نسجّل قبولك للميثاق — جرّب مرة ثانية.» (button resets). Success → 900 ms → `/home`.

## 7. `/complete-profile` (`rd`, 11890)
Auth layout. h1 «أكمل بياناتك» (30/1.35) · 16/1.95 muted «مرة واحدة فقط — صار كل أعضاء الدائرة يسجّلون بأسمائهم وأرقامهم.» · [error «ما قدرنا نحفظ بياناتك — راجعها وجرّب مرة ثانية.»] · profile fields gap18: «الاسم الكامل» (placeholder «الاسم الثلاثي بالعربية»; Arabic letters 3–80 → «اكتب اسمك الكامل بالحروف العربية.»), «رقم الواتساب», «عنوان السكن» + privacy note (§4 #3) · primary xl full «احفظ ونستمر». API `PUT users/me/profile`.

## 8. `/reset/:token` (`Q`, 12650)
Auth layout. **API** `GET`/`POST auth/password-reset/{token}`.
- checking: skeleton 160. invalid: h1 «الرابط لم يعد صالحًا» · 16 muted «رابط تغيير كلمة السرّ يُستخدم مرة واحدة ويصلح 24 ساعة. اطلب رابطًا جديدًا من الإدارة.» · secondary «إلى تسجيل الدخول».
- form: h1 «كلمة سرّ جديدة» · 14 muted «${name} — اسم المستخدم: ${username}» · «كلمة السرّ الجديدة» (≥10 «عشرة أحرف على الأقل») · «أعد كتابتها» («لا تطابق كلمة السرّ أعلاه») · 14 faint «بعد الحفظ تُغلق كل جلساتك على كل الأجهزة، وتدخل من جديد.» · errors 429 «محاولات كثيرة متتالية — انتظر دقيقة ثم جرّب مرة ثانية.» / «ما قدرنا نحفظ كلمة السرّ — جرّب مرة ثانية.» · primary xl «احفظ كلمة السرّ».
- done: «تم تغيير كلمة السرّ» · «ادخل الآن بكلمة السرّ الجديدة.» · primary «تسجيل الدخول».

## 9. `/home` (`$s`, 5165) — tab «الرئيسية»
- **Roles:** all members. **API:** `GET cases/focus`, `cases/queue`, `cases`, `cases/awaiting-delivery`, `contributions/me`, `circle`. Reloads on app focus / back online.
- Phone has the root header; the page title «الرئيسية» is screen-reader only. (Greeting «صباح النور|مساء النور يا ${first}» and «بذرة واحدة، مكان واحد» are desktop only.)
- **Order:**
  1. offline / refresh-failed notice (§0.14).
  2. **Awaiting delivery** cards: chips [gold «اكتمل الجمع»][category]; Sunbula w64 full + title (display semibold 20/1.45, 3 lines) + 15/1.8 muted «اكتمل الجمع بفضل الله. أوصل الأمانة لأهلها، ثم اكتب تقرير التسليم.» (I'm guarantor) | «اكتمل الجمع بفضل الله. يوصلها الآن ${guarantor} بيده.»; 13 faint «تأخّر تقرير التسليم عن موعده.» | «يُوثَّق التسليم قبل ${d month}.»; my-grain row; guarantor: primary «اكتب تقرير التسليم».
  3. loading skeleton (hero card: chip 96×28, line 70%×32, circle 208, block 160×48, button-height bar) a11y «نحمّل حالة التركيز».
  4. failed: empty state «لم تصلنا الصفحة» / «حين يعود الاتصال نفتحها لك.» | «الخلل عندنا لا عندك. مساهماتك محفوظة كما هي.» / «جرّب مرة ثانية».
  5. **Focus present:** section «حالة التركيز» + note «${ji(months)} لهذه الحالة» → **Focus hero** (below) → urgent cards → section «رحلة هذه الحالة» + journey card (current step 2).
     - Next unpublished case instead: section «الحالة القادمة» + card: chips [quiet «لم تُنشر بعد»][category]; title display semibold 22/1.45; body 16/1.95 muted; 14/1.8 faint «الأولى في الطابور. تفتح المساهمة حين تنشرها اللجنة حالةَ تركيز.»
     - None: empty state «لا حالة تركيز مفتوحة الآن» (if anything awaits delivery) | «لا حالة تركيز بعد» / «اكتملت الحالة السابقة، وتنشر اللجنة التالية حين تراجعها.» | «الدائرة تتأسس. أول حالة تصل من ضامن يعرف أهلها.» / «اطرح حالة» → `/cases/new`.
  6. Last completed card: 13 faint «آخر ما اكتمل» + gold «مكتملة»; title 16 semibold; text link 14 «لحظة الاكتمال» → `/cases/:id/complete`. Next-in-queue card (only with a focus): «التالية في الطابور» + category; title; 14 muted «المطلوب ${amount} د.ل».
  7. (with a focus) centred text button «تعرف حالة محتاجة؟ اطرح حالة».
  8. Context: section «الدائرة هذا الشهر» + card: gaveThisMonth (display medium 40/1.1 emph) + «من ${W(members, عضو-acc)} ساهموا» 15 muted; 14pt contributor dots (≤ 30 members; gold = gave), a11y «ساهم ${n} من ${t} عضوًا»; 14/1.85 faint «الدائرة تتحرّك معًا — بلا أسماء ولا مبالغ.» + « ${Ys}.» where Ys = «اليوم آخر أيام الدورة» | «بقي ${W(d, يوم)} على إغلاق الدورة»; Ayah (سبأ 39).
- **Focus hero** (`Ks`): paper card radius 20, px22 py22 gap20: chips [lock «فكّ رقبة» if emergency][category] → title display semibold 24/1.45 → Seal 208 (+ glowing next grain when I have an unconfirmed contribution) + 14 muted «${n} من 7 حبّات» → «المتبقي لتكتمل» 14 faint + remaining (display medium 48, 38 if > 6 chars, count-up) + «د.ل» 16 muted + double rule 200 wide → facts (dt 13 faint / dd figure 17): «جمعنا», «المطلوب», «ساهم» «${n} من ${members}» → my-grain row (paper-2): «وصلت مساهمتك» | «حبّتك في السنبلة» + «تُحتسب حين…» | «أكّدتها اللجنة، بارك الله فيك.» | «أكّدها الضامن، بارك الله فيك.» → give xl «سجّل مساهمتك» | «سجّل مساهمة أخرى» → guarantor row: avatar 42 + «الضامن: ${name}» | «أنت ضامن هذه الحالة» + «يوصلها بيده» | «توصلها بيدك» + secondary WhatsApp «تواصل» (a11y «تواصل مع ${name} على واتساب»). Long summary shown under the card 16/1.95 muted.
- **Urgent card** (`Js`): 1.5 clay border; chips [lock «فكّ رقبة»][category]; Sunbula w56 + title 20 + «المتبقي ${rem} د.ل من ${target}» 15 muted + «الموعد الحرج: ${d month}» 15 clay-ink; my-grain; give «سجّل مساهمتك»; text «التفاصيل».
- **Journey** (`ts`): «طُرحت» · «راجعتها اللجنة» · «نجمع الآن» · «يوصلها الضامن» (26pt circles, dashed connectors for future).

## 10. Contribution sheet (`Vs`, 4469)
- Opened from «سجّل مساهمتك». Stepper «الطريقة» · «التفاصيل» · «التأكيد» (a11y «الخطوة n من 3»).
- Header: 13 faint «مساهمتك في حالة التركيز» + title display semibold 20 (2 lines) + 44 close X (a11y «إغلاق»).
- **Method** fieldset «كيف ستساهم؟» (display semibold 14 emph): three cards «تحويل» / «نقدًا» / «عينًا» (radius 14, selected inset 2 accent). Bank disabled when the guarantor has no account → 13 faint «التحويل غير متاح: لم يضف الضامن حسابه بعد.»
- Before choosing: 15/1.9 muted «اختر الطريقة، ثم نكمل التفاصيل. لا مبلغ مقترح ولا حدّ أدنى — أنت أعلم بما تستطيع.»
- **Bank:** «حساب الضامن · ${bankName}» + holder 17 semibold + copy rows «رقم الحساب» / «الآيبان» (panel row, figure 19, copy button «انسخ» → «نُسخ» for 2 s).
- **Cash:** panel «اتفق مع ${guarantor} على موعد التسليم.» (own case: «المبلغ عندك أصلًا: سجّله ليظهر في السجل.») + WhatsApp «تواصل».
- **Amount** (bank/cash): «المبلغ» suffix «د.ل», decimal, max 11, figure 20; Arabic-Indic digits accepted; rule `^\d{1,8}(\.\d{1,2})?$` > 0 → «اكتب المبلغ بالأرقام، مثل 250.»
- **In kind:** «ماذا ستقدّم؟» items editor (placeholder «أرز 25 كغ», then «صنف آخر», max 200 chars, ≤ 30 items, «أضف صنفًا», delete a11y «حذف ${item}») → Ayah (البقرة 267) → tayyibat checkbox «أشهد أنها من الطيّبات التي أرضاها لنفسي» / «شهادتك بينك وبين الله — نحفظها ولا نعرضها.»; errors «اكتب صنفًا واحدًا على الأقل.» / «بقيت شهادتك أنها من الطيّبات.»
- Own case: «أنت ضامن هذه الحالة، فيؤكّد مساهمتك عضو آخر من اللجنة.»
- Footer: give «سجّل المساهمة» (disabled until a method) + lock note 13/1.7 faint «مبلغك» | «ما تقدّمه» + « » + `gs`.
- Errors: 400 «لم تعد هذه الحالة تستقبل مساهمات الآن. أغلق الورقة وحدّث الصفحة.»; other «ما قدرنا نحفظ مساهمتك — جرّب مرة ثانية.»; offline «لست متصلًا الآن. ما كتبته باقٍ هنا، أعد المحاولة حين يعود الاتصال.»
- **Confirmation:** Seal 196 (pale next grain) + «حبّتك ${_s}» → h2 display semibold 28/1.4 «وصلت مساهمتك، بارك الله فيك» → status list «سجّلتها» / «الآن» → «بانتظار تأكيد اللجنة» | «بانتظار تأكيد الضامن» + «أنت ضامن هذه الحالة، فيؤكّدها عضو آخر من اللجنة. يصلك تنبيه حين تُؤكَّد.» | «يصلك تنبيه حين يؤكّدها ${first}» → reference «رقم المرجع — احفظه لنفسك» → lock note «الصدقة سرّ — لا مشاركة ولا إعلان. مبلغك|ما قدّمته» + `gs` → Ayah (البقرة 274) → primary «تمّ» + text «عرض مساهماتي» (→ `/me#contributions`). Closing fires the reminder prompt after 350 ms.
- **API:** `POST cases/{id}/contributions`.

## 11. Reminder prompt (`U`, 3300)
Triggered after a contribution (`infaq:reminder-prompt`), once (`infaq:push-ask-dismissed`).
- Web on iPhone (not installed) → **install sheet**: «ثبّت إنفاق على شاشتك» / «يفتح كتطبيق، وتصلك التذكيرات.» / «اضغط زرّ المشاركة» «أسفل المتصفح في سفاري» / «اختر «إضافة إلى الشاشة الرئيسية»» «ستجد السنبلة بين تطبيقاتك» / «فهمت» / «لاحقًا». **Not applicable to the native app** (Q5).
- Otherwise **dialog**: 52 chip tile with bell → «نذكّرك حين تُفتح الدورة؟» (display semibold 24) → 15/1.95 muted «تذكير واحد هادئ في بداية كل شهر، ثم تنبيه حين يؤكّد الضامن مساهمتك. لا استعجال ولا إلحاح.» → [14 clay-ink «ما قدرنا نفعّل التنبيهات — جرّب مرة ثانية من صفحة التنبيهات.»] → primary lg full «نعم، ذكّرني» + text «لاحقًا».

## 12. `/cases`, `/cases/network`, `/cases/done` (`El`, 7820) — tab «الحالات»
- **API:** `GET cases/board`. Title row: h1 display semibold 28/1.35 «الحالات» + (queue tab) secondary «اطرح حالة» (+ icon). Tabs (solid sliding indicator, 44 high): «الطابور» (focus + waiting count) · «لوحة الشبكة» · «المكتملة». Tab = route (replace).
- Lines: queue «حالة واحدة تُجمع، والبقية تنتظر دورها بإنصاف.» · network «حالات تحتاج معارف لا مالًا — معرفتك قد تكون هي الصدقة.» (phone: «معرفتك قد تكون هي الصدقة.») · done «قصص الأثر بلا أسماء ولا مبالغ — نحفظ الخير ونستر أهله.»
- Loading: card 150 + two rows 84, a11y «نحمّل الحالات». Failed: «لم تصلنا الحالات» / «حين يعود الاتصال نفتحها لك.» | «الخلل عندنا لا عندك.» / «جرّب مرة ثانية».
- **Queue:** focus cards (4pt start border accent/clay): chip lock «فكّ رقبة» | solid «حالة التركيز», category, 13 faint «تُجمع الآن»; title display semibold 22; meta 14 muted «المتبقي ${n} د.ل» | «احتياجات عينية» · ${ji(months)} · «الضامن ${name}»; mini row. Emergency-review cards: lock chip + 13 clay-ink «تراجعها اللجنة الآن»; title 21; «إن اعتمدتها اللجنة، تُفتح للجمع بجانب حالة التركيز — لأن إنقاذ إنسان مقدَّم على كل ترتيب.» Section «في الانتظار» note «تُفتح بالترتيب»: rows with 36 position circle (a11y «الدور ${n}»), title 16 semibold, category chip + «المطلوب ${n} د.ل» | «احتياجات عينية», score figure 20 + «تقييم اللجنة». Empty: «لا أحد ينتظر الآن» / «الطابور فارغ[ بعد حالة التركيز]. إن عرفتَ أهل حاجة بنفسك، كن ضامنهم.» / «اطرح حالة». Context card «كيف يُرتّب الطابور؟» / «تقييم اللجنة على خمسة محاور يحدّد الأولوية — لا أقدمية ولا واسطة. حالة «فكّ رقبة» وحدها تُقاطع الترتيب.»
- **Network:** cards: stale notice «ما زالت تنتظر منذ ${W(days)} — لعلّ معرفتك تصلها.»; 40 chip icon tile (briefcase / stethoscope / share) + chip + `fs(days)`; title link 22; body 15/1.85 (5 lines); footer: guarantor «افتحها في ضماناتي» + «أنت ضامنها، والعروض تصلك وحدك» | offered «وصل عرضك للضامن» | primary md «أقدر أعاون» + 13 faint «العرض يصل للضامن وحده». Empty: «لا أحد يطلب معرفة الآن» / «حين يحتاج أحد عملًا أو طبيبًا أو مشورة، يظهر هنا — ومعرفتك قد تكون هي الصدقة.»
- **Done:** cards: Sunbula w26 full + 13 faint «${month}[ · ${W(months, شهر)}]» + gold «مكتملة»; title 22; story 15/1.85 (6 lines) or faint «وصلت الأمانة لأهلها. تراجع اللجنة قصتها قبل نشرها هنا.»; «مرجع الإثبات: ${code}». Empty: «لم تكتمل حالة بعد» / «حين تكتمل أول حالة، تبقى قصتها هنا بلا أسماء ولا مبالغ.»

## 13. Network offer sheet (`ul`, 7389)
Category label 14 faint + title display semibold 23 → textarea «كيف تقدر تعاون؟» (max 1000; < 5 → «اكتب سطرًا على الأقل، ليعرف الضامن كيف تعاون.») → lock 14/1.8 muted «يصل للضامن وحده، وهو من يربطك بأهل الحالة إن رأى ذلك مناسبًا.» → [error «ما قدرنا نرسل عرضك — جرّب مرة ثانية.» / «لست متصلًا الآن. ما كتبته محفوظ، أرسله حين يعود الاتصال.»] → primary «أرسل العرض للضامن». Draft autosaved. API `POST cases/{id}/offers`.

## 14. `/cases/:id` (`ol`/`al`, 6947)
- **API:** `GET cases/{id}`. Back title / chip / next line by status:
| Status | Back title | Chip | Next line |
|---|---|---|---|
| SUBMITTED, UNDER_REVIEW | «عند اللجنة» | quiet «تراجعها اللجنة» | «نخبر الضامن بالقرار حين يصدر.» |
| REJECTED | «قرار اللجنة» | quiet «لم تُقبل» | — |
| APPROVED + NETWORK | «على لوحة الشبكة» | tint network chip | «العروض تصل للضامن وحده.» |
| APPROVED | «حالة في الطابور» (+ note «الثانية»…) | tint «في الطابور — ${B(pos)}» | «تُفتح للجمع حين تكتمل حالة التركيز.» |
| FOCUS | «فكّ رقبة» \| «حالة التركيز» | lock \| solid | — |
| DELIVERING | «اكتمل الجمع» | gold «اكتمل الجمع» | «يُوثَّق التسليم قبل ${d month}.» |
| RESOLVED | «سُلّمت الأمانة» | tint «سُلّمت · موثّقة» | «بقي تقرير الأثر، وبه تكتمل.» |
| CLOSED | «حالة مكتملة» | gold «مكتملة» | — |
- **Tree:** chips → h1 display semibold 28/1.45 → Seal 180 + 14 muted (`ss` | «اكتملت السنبلة» | «تبدأ حين يحين دورها»; none for NETWORK/REJECTED) → body 16/2 → «الموعد الحرج: …» → facts (13/18): «المطلوب», «جمعنا», «ساهم» («لا أحد بعد» | W(n, عضو)), «تقييم اللجنة», «على اللوحة منذ» | «في الطابور منذ», «اكتملت في», «المدّة» → FOCUS give «سجّل مساهمتك» → CLOSED section «ماذا تغيّر؟» (story or «وصلت الأمانة لأهلها. تراجع اللجنة قصتها قبل نشرها هنا.» + «مرجع الإثبات: …») → REJECTED card «ما كتبته اللجنة لك» + reason | «لم تكتب اللجنة سببًا.» + «هذا السبب لك وحدك وللجنة.» → guarantor block («أنت ضامن هذه الحالة» / «تعرف أهلها وتوصلها بيدك» + secondary «عدّل الحالة» | «الضامن: ${name}» / «يعرف أهل الحالة ويوصلها بيده» + «تواصل») + next line; pending edit «لك تعديل عند اللجنة. تراه أنت وهي فقط، ويبقى هذا النص حتى توافق.» → context: «أين وصلت؟» vertical journey (financial: «طُرحت» «راجعتها اللجنة» «في الطابور» «نجمع» «يوصلها الضامن»; network: «طُرحت» «راجعتها اللجنة» «على لوحة الشبكة» «يكتب الضامن ما تغيّر») + privacy card «ما تراه وصف بلا أسماء. هوية أهل الحالة عند اللجنة والضامن فقط.»
- **States:** loading (chip 128×32, block 320, card 78); missing «هذه الحالة ليست هنا» / «ربما تغيّر حالها، أو أن الرابط غير كامل.» / «إلى الحالات»; failed «لم تصلنا الحالة» / «تأكّد من اتصالك، ثم جرّب مرة ثانية.» / «جرّب مرة ثانية».

## 15. `/cases/new/:step?` (`Wl`, 8521) — hideTabs
- **API:** `GET cases/submission`, `POST cases`. Back «طرح حالة» + note «${step} من 5». Stepper «النوع» · «الحاجة» · «أهل الحالة» · «صلتك» · «الأمانة». Draft autosaved per user.
- Blocked: «بين يديك ${W(n, حالة)} الآن» / «يضمن العضو ${W(limit, حالة)} على الأكثر في وقت واحد، ليعطي كل حالة حقّها. حين تكتمل واحدة، اطرح التالية.» / «إلى ضماناتي».
- Draft banner (step 1): «هذه مسودّتك من المرة الماضية.» + «ابدأ من جديد» → dialog «نبدأ من جديد؟» / «تُمسح المسودّة من هذا الجهاز، ولا يمكن استرجاعها.» / «نعم، امسحها» / «رجوع».
- **1 النوع:** «أنت الضامن — تحمل الأمانة من الطرح إلى التوثيق. ما نوع الحالة؟» · radio cards «حالة مالية» «مبلغ محدّد — علاج، دين، ترميم…» / «احتياجات عينية» «مواد وأغراض — مؤونة، أجهزة، أثاث…» / «حالة شبكة» «تحتاج معارف لا مالًا — عمل، طبيب، مشورة…» · «أقرب وصف للحاجة» category chips. Errors «اختر نوع الحالة.» / «اختر أقرب وصف للحاجة.»
- **2 الحاجة:** «وصف الحاجة» (max 1000; helper «اكتب الحاجة لا الأشخاص — هذا الوصف يراه الأعضاء.»; < 10 «اكتب سطرًا على الأقل: ما الحاجة، وما الذي يسدّها؟») · financial «المبلغ المطلوب» د.ل (helper «بالدينار الليبي، كما في تقدير التكلفة.»; «اكتب المبلغ رقمًا، مثل 8000.») · «كم فردًا تخدم هذه الحالة؟» (helper «قد يظهر للأعضاء في عنوان الحالة، بلا أسماء.»; 1–50 «اكتب العدد رقمًا، من 1 إلى 50.») · non-network clay toggle «فكّ رقبة؟» / «إنقاذ من ضائقة حرجة: دَين خانق، علاج لا يحتمل التأجيل، خطر داهم.» → Ayah (البلد 11–16) + date «الموعد الحرج» (placeholder «إن كان له موعد»; past → «هذا الموعد مضى — اختر موعدًا قادمًا.») + 14/1.7 clay-ink «تُقاطع الطابور بموافقة اللجنة فقط، وتُفتح للجمع بجانب حالة التركيز.»
- **3 أهل الحالة:** clay banner «هذه التفاصيل تراها اللجنة فقط — لا تظهر لأي عضو.» · «الاسم الكامل» (helper «الاسم كما في الهوية.»; «اكتب الاسم كما في الهوية.») · «رقم الهاتف» («اكتب رقمًا تصل به اللجنة لأهل الحالة.») · «الحي والمدينة» («اكتب الحي والمدينة على الأقل.») · «وضع أهل الحالة» (max 2000; helper «من يعيل، وما الدخل، وما الذي جُرّب قبل هذا.»; «اكتب سطرًا على الأقل عن وضعهم.») · «الإثباتات» list (row: report icon, text, «قدّمه أهل الحالة بأنفسهم», remove a11y «أزل: ${t}») + tertiary «أضف إثباتًا» → inline form «ما الإثبات؟» (helper «صف الورقة أو الصورة واحتفظ بها عندك — تطلبها منك اللجنة إن احتاجتها.»; «صفه بكلمات قليلة، مثل: تقدير التكلفة من المقاول.») + checkbox «قدّمه أهل الحالة بأنفسهم» («لا نقبل إلا ما قدّمه أهل الحالة بأنفسهم.») + «أضفه» / «إلغاء»; unadded text → «أضف هذا الإثبات أو ألغه، ثم نستمر.» · footer 14/1.8 faint «الصور المسموحة هي ما قدّمه أهل الحالة بأنفسهم، لمكان أو ورقة — لا يلتقط الأعضاء صورًا لأحد، ولا صور لأشخاص أبدًا.»
- **4 صلتك:** «ما صلتك بأهل الحالة؟» (helper «مثل: جيران قدامى، أعرفهم منذ 15 سنة. تقرؤه اللجنة فقط.»; «اكتب كيف تعرفهم، ولو بكلمات قليلة.») · toggle «قريب من الدرجة الأولى؟» / «إن كانوا كذلك يُعلَن للجنة، وتُستبعد من تقييم هذه الحالة.» · 15/1.95 muted «إعلان تعارض المصالح ليس اتهامًا — هو حماية للأمانة ولك. اللجنة تُقدّر الصراحة.»
- Steps 1–4 footer: primary «نستمر» + 13 faint «تُحفظ مسودّتك تلقائيًا على هذا الجهاز».
- **5 الأمانة:** Seal 120 → 14 faint «شهادة الأمانة» → display semibold 26/1.75 «أشهد أن ما ذكرتُ حقّ، وأني أحمل هذه الأمانة كاملة: أستلم، وأوصل، وأوثّق — والله على ما أقول شهيد.» → Ayah (النساء 58) → hold button **2000 ms**: «اضغط مطوّلًا للتوقيع» / «واصل الضغط…» / «نرسلها للجنة» (a11y «اضغط مطوّلًا لتوقيع شهادة الأمانة») → 14 faint «اضغط مطوّلًا — ثانيتان، لحظة متأنية». Errors «ما قدرنا نرسل الحالة — جرّب مرة ثانية. كل ما كتبته محفوظ على هذا الجهاز.» / «لست متصلًا الآن. كل ما كتبته محفوظ على هذا الجهاز — وقّع حين يعود الاتصال.»
- **Success** (no shell): Seal 160 → «وصلت الحالة إلى اللجنة» (28/1.45) → «تُراجع بسرّية تامة، ونوافيك بالقرار. شكرًا لأنك حملت الأمانة.» → primary xl «العودة لضماناتي».

## 16. `/cases/:id/edit` (`Kc`/`Wc`, 6598) — guarantor, hideTabs
- **API:** `GET`/`PUT cases/{id}/content`, `DELETE cases/{id}/content/pending`. Back «تعديل الحالة».
- Status block: pending «تعديلك عند اللجنة، أرسلته ${xs}. الحالة كما هي حتى توافق، وما تراه هنا هو نصّك المقترح: غيّره وأرسله من جديد إن شئت.» + «اسحب التعديل» (dialog «تسحب التعديل؟» / «لا تنظر فيه اللجنة، وتبقى الحالة كما هي الآن.» / «نعم، اسحبه» / «رجوع»; error «ما قدرنا نسحبه — جرّب مرة ثانية.»); last rejected «لم تعتمد اللجنة تعديلك السابق» + reason + «${xs} · الحالة كما كانت»; last approved «اعتمدت اللجنة تعديلك الأخير ${xs}.»; then «قيّمت اللجنة هذه الحالة، فيصلها تعديلك أولًا. تبقى الحالة كما هي، ويستمر الجمع، حتى توافق.» | «لم تقيّم اللجنة هذه الحالة بعد، فيُحفظ تعديلك مباشرة وتقرؤه بنصّه الجديد.»
- Sections «النوع» («لم يعد نوع هذه الحالة يتغيّر. وصف الحاجة يتغيّر.»), «الحاجة» («اكتمل الجمع، فالمبلغ ثابت.»), «أهل الحالة», «صلتك» — same fields as §15. Extra rule «وصلك ${vs} د.ل لهذه الحالة. اكتب مبلغًا لا يقلّ عنها.»
- Submit primary «أرسل التعديل للجنة» | «احفظ التعديل» + «لم تغيّر شيئًا بعد.» | «يبقى النص السابق في سجل الحالة عند اللجنة.» Errors: «تغيّرت الحالة بعد أن فتحتها هنا.» + «افتح النص الحالي»; TRACK_LOCKED «لم يعد نوع هذه الحالة يتغيّر. أعده كما كان، ثم أرسل التعديل.»; AMOUNT_LOCKED «اكتمل الجمع، فلم يعد المبلغ يتغيّر.»; AMOUNT_BELOW_CONFIRMED «وصلك أكثر من هذا المبلغ. اكتب مبلغًا لا يقلّ عمّا أكّدته.»; DATE_PASSED «الموعد الحرج مضى — اختر موعدًا قادمًا.»; CASE_REJECTED «لم تقبل اللجنة هذه الحالة، فلا تُعدَّل.»; default «ما قدرنا نحفظ التعديل — جرّب مرة ثانية. ما كتبته محفوظ على هذا الجهاز.»; offline «لست متصلًا الآن. ما كتبته محفوظ على هذا الجهاز — احفظه حين يعود الاتصال.»
- Saved: 56 chip check → «وصل تعديلك إلى اللجنة» | «حُفظ التعديل» → «تبقى الحالة كما هي حتى يوافق أحد أعضائها، ونخبرك بالقرار.» | «الحالة الآن بنصّها الجديد.» → «إلى الحالة».
- Other states: «لا تعديل هنا» / «يعدّل الحالة ضامنها وحده.» / «إلى الحالات»; «لم تُقبل هذه الحالة» / «ما رفضته اللجنة لا يُعدَّل. اقرأ سببها، ثم اطرح الحالة من جديد إن تغيّر الأمر.» / «اقرأ السبب»; loading a11y «نفتح الحالة».

## 17. `/ledger` (`Y`, 8218) — tab «السجل»
- **API:** `GET cycles`, `GET cycles/{month}/ledger`. h1 display semibold 26/1.35 «السجل» + 15 muted «أمانة كاملة للجمع، وستر كامل للأشخاص.» Month chips (horizontal scroll; solid selected).
- Summary card (spine, radius 20): «دورة ${month year}» + «بالدينار الليبي»; «جُمع ومؤكّد» · «صُرف» · «مُرحّل للدورة القادمة» (figure 22).
- Privacy row (eye-off): «لا أسماء ولا مبالغ فردية في هذا السجل — المبلغ الفردي لا يراه إلا صاحبه، وللتحقّق: ضامن الحالة واللجنة والمدقّق والإدارة.»
- «حركات الدورة» + W(n, حركة); rows: 42 icon tile; «مساهمة|صرف · ${method}» | «تقرير تسليم»; 13 faint «${d month} · ${caseSummary}»; chip «بانتظار الضامن» (quiet) | «موثّقة» | «أكّدها الضامن».
- Context: «مطابقة الدورة» — «وصلت كما سُجّلت» / «فروقات».
- States: offline «لست متصلًا الآن.» + « نعرض آخر ما حفظناه، ${datetime}.»; refresh error «ما قدرنا نحمّل السجل — جرّب مرة ثانية.»; loading skeleton + «نجمع الحركات…»; failed «لم تصلنا الصفحة» / «حين يعود الاتصال نفتح السجل لك.» | «الخلل عندنا لا عندك. حركاتك محفوظة كما هي.»; empty open «الدفتر مفتوح، والصفحة بيضاء» / «أول مساهمة في دورة ${month} تُسجَّل هنا — بلا اسم ولا مبلغ.» / «اذهب لحالة التركيز»; empty closed «لا حركات في هذه الدورة» / «لم تُسجَّل فيها مساهمة ولا صرف.»

## 18. `/me` (`ed`, 11470) — tab «دائرتي»
- **API:** `GET users/me`, `GET cases`, `GET contributions/me`, unread count.
- Header: 64 avatar (solid chip, display bold 24 initial) + username display bold 24 + 14 faint «عضو منذ ${month}» + chips «عضو», «ضامن — حالة واحدة» | «ضامن — ${n} حالات», «عضو لجنة».
- Charter band (ayah-bg, 2pt gold top/bottom): Amiri bold 18 «الميثاق» + 12 faint «قبلته في ${yyyy-mm-dd}» + outline button «اقرأ الميثاق» → charter sheet («الميثاق», version line, «أتعهد بصفتي عضوًا في دائرة إنفاق:», 7 pledges, secondary «تمّ»).
- **My contributions** (`#contributions`): «مساهماتي»; loading a11y «نحمّل مساهماتك»; error «لم تصلنا مساهماتك. هي محفوظة كما هي.» + «جرّب مرة ثانية»; empty «لم تزرع حبّتك الأولى بعد» / «حين تساهم في حالة التركيز، تظهر مساهمتك هنا.» / «اذهب لحالة التركيز»; rows (first 5): grain 14 + case summary + «${method} · ${xs}[ · ${ref}]» + «أكّدتها اللجنة» | «أكّدها الضامن» | `_s` + amount «${vs} د.ل» or items «، »; «أظهرها كلها (${n})»; footer `gs`.
- Menu card: «التنبيهات» [+ «${n} غير مقروءة»] · «ضماناتي» (if guarantor) · «اللجنة — المراجعة والتقييم» (COMMITTEE/ADMIN) · «الإدارة — الدعوات والأعضاء» (ADMIN) · «المظهر الداكن» + switch · «تسجيل الخروج».

## 19. `/notifications` (`nd`, 11800)
- **API:** `GET notifications/me`; tap → `POST notifications/{id}/read` then go to `path`; `POST notifications/me/read-all`.
- h1 display bold 24 «التنبيهات» + 14 faint «ما يخصّك من حركة الدائرة — بلا ضجيج.» + text «علّم الكل كمقروء» (if unread).
- Rows: card px20 py16 (unread paper + border; read bg + divider): 8pt dot (emph when unread); title 14 (semibold when unread, sr « — غير مقروء») + time 12 faint; body 14 muted. Loading 3×76 skeleton. Empty «لا تنبيهات بعد» / «حين تتحرّك حالة تخصّك — تأكيد مساهمة، أو حالة تركيز جديدة — يصلك التنبيه هنا.»
- Context card «التنبيهات على هذا الجهاز»: on «مفعّلة — تصلك هنا ولو كان التطبيق مغلقًا.» + «أوقفها على هذا الجهاز»; off «نخبرك حين يؤكّد الضامن مساهمتك أو تُفتح حالة جديدة — مرّات قليلة، بلا إزعاج.» + «فعّلها»; denied «التنبيهات محجوبة من إعدادات المتصفح لهذا الموقع — يمكنك السماح بها من هناك متى شئت. وتبقى كلها في هذه الصفحة.»; error «ما قدرنا نحفظ التغيير — جرّب مرة ثانية.» (iOS wording for "denied" → Q6.)

## 20. `/guarantor` (`Pu`, 10725) — «ضماناتي»
- **API:** `GET cases` (mine), `GET cases/{id}/contributions`, `GET cases/{id}/offers`, `GET users/me/bank-account`. Back «ضماناتي» → `/me`.
- States: refresh error «ما قدرنا نحدّث الصفحة — نعرض آخر ما وصلنا.»; loading (190 card + 2×76) a11y «نحمّل ضماناتك»; failed «لم تصلنا الصفحة» / «الخلل عندنا لا عندك. كل ما أكّدته محفوظ كما هو.» | «حين يعود الاتصال نفتحها لك.»; empty «لا حالة بين يديك الآن» | «لم تضمن حالة بعد» / «تعرف أهل حالة محتاجة؟ اطرحها، وتكون أنت ضامنها.» / «اطرح حالة».
- **Case block** (`Au`): status chips («وصلت للجنة», «تراجعها اللجنة», «في الطابور», «حالة التركيز», «اكتمل الجمع», «سُلّمت · موثّقة», «مكتملة», «لم تُقبل», «على لوحة الشبكة») + lock + category; DELIVERING/RESOLVED: Seal 150 full, title, «اكتملت السنبلة: ${vs} د.ل بين يديك. أوصلها لأهلها، ثم اكتب كيف.» + «مضى الموعد. تعود المساهمات لحالاتك حين ترسل التقرير.» | «يُوثَّق التسليم قبل ${d month}.» or «وُثّق التسليم. بقي أن تكتب ماذا تغيّر لأهل الحالة، وبه تكتمل.» + primary «اكتب تقرير التسليم» | «اكتب تقرير الأثر»; otherwise Sunbula 76 + title + «جمعنا ${x}[ من ${t}] · ساهم ${n}[ من ${m}]» + quiet chips «${W(c, مساهمة)} بانتظارك», «${ji(months)}»; link «عدّل الحالة».
- **Contributions** (`Ou`): «بانتظار تأكيدك» + «${p} من ${n}» | «المساهمات» + W(n, مساهمة); «أكّد الكل»; «لا شيء ينتظرك. كل ما وصلك أكّدته.»; rows: «${name} · ${method}[ — items]», caption, «${xs}[ · ${ref}]», amount; primary md «أكّد الاستلام» (a11y «أكّد استلام مساهمة ${name}») + text «وصلني مبلغ آخر» → dialog «وصلك مبلغ مختلف؟» / «سجّل ${name} مبلغ ${vs} د.ل. اكتب ما وصلك فعلًا، فهو الذي يُحتسب للحالة.» / «المبلغ الذي وصلك» / «أكّد الاستلام» / «رجوع»; confirmed «أكّدتها» ± «سُجّلت ${vs} د.ل، والمحتسب ما وصل.»; blocked «مساهمتك أنت — ${_s}.»; failed «ما قدرنا نحفظ التأكيد — جرّب مرة ثانية.» + «أعد المحاولة»; «أظهر كل ما أُكّد (${m})»; lock «الأسماء والمبالغ هنا لتطابق ما وصلك. تراها اللجنة والمدقّق والإدارة للتحقّق فقط، ولا تظهر في السجل.» FOCUS without any: «لا شيء ينتظرك» / «نخبرك حين تصل مساهمة جديدة لهذه الحالة.»
- **Offers** (network): «من يقدر يعاون» + W(n, عرض); empty «لا عروض بعد. نخبرك حين يقدر أحد يعاون.»; rows: name + time + «تواصل»; text; lock «العروض تصلك وحدك. أنت من يربط بينهم وبين أهل الحالة، إن رأيت ذلك مناسبًا.»; secondary «وصلت المعرفة لأهلها» + «حين تُقضى الحاجة، اكتب كيف.»
- **Context:** «دورك كضامن» numbered steps (financial: «أكّد المساهمات» «كل ما يصلك، يومًا بيوم» · «اكتمل الجمع» «وحده، حين يبلغ المؤكَّد المطلوب» · «تقرير التسليم» «خلال 14 يومًا من الاكتمال» · «تقرير الأثر» «ماذا تغيّر لأهل الحالة»; network: «اقرأ العروض» «تصلك وحدك، وأنت تختار من يناسب» · «اربط بينهم» «برضا أهل الحالة» · «تقرير التسليم» «حين تُقضى الحاجة» · «تقرير الأثر» «ماذا تغيّر لأهل الحالة») → **bank account** card → «حالات ضمنتها سابقًا».
- **Bank account** (`vu`): «حسابك المصرفي» + «غيّره»; «المصرف», «صاحب الحساب», «رقم الحساب», «الآيبان»; no account «بدونه لا يستطيع الأعضاء المساهمة بتحويل مصرفي.»; incomplete «أكمل اسم المصرف وصاحب الحساب، ليصل التحويل دون خطأ.»; error «لم تصلنا بيانات حسابك.»; loading a11y «نفتح بيانات حسابك»; footer «يُحفظ مشفّرًا، ويظهر للأعضاء حين تكون حالتك مفتوحة للمساهمة.» Form: «اسم المصرف» (select, «اختر المصرف» … «أخرى» → «اكتب اسم المصرف»), «اسم صاحب الحساب كما هو في المصرف», «رقم الحساب», «الآيبان (إن وُجد)» (helper «اتركه فارغًا إن لم يعطك المصرف واحدًا.»); errors «اختر المصرف.» «اكتب اسم المصرف.» «اكتب الاسم كما هو في المصرف.» «اكتب رقم الحساب كاملًا، أرقامًا فقط.» «الآيبان الليبي يبدأ بـ LY وبعده 23 رقمًا.» «في هذا الآيبان رقم غير صحيح. راجعه حرفًا حرفًا.» «ما قدرنا نحفظ الحساب — جرّب مرة ثانية.» «لست متصلًا الآن. ما كتبته باقٍ هنا.»; primary «احفظ الحساب» + «رجوع»; «تصل للجنة رسالة بأن بيانات حسابك تغيّرت، حمايةً لك وللمساهمين.»

## 21. `/guarantor/cases/:id/delivery` (`Wu`) — «تقرير التسليم», hideTabs
- Allowed: DELIVERING, or NETWORK + APPROVED. Draft autosaved. API `POST cases/{id}/delivery-report` → `/guarantor`.
- Chip «حالة شبكة» | gold «اكتمل الجمع» + «${title}[ · ${vs} د.ل]» → due pill («مضى الموعد — أرسله لتعود المساهمات لحالاتك» clay | «اليوم آخر موعد للتقرير» | «أمامك ${W(d, يوم)} من 14 — على مهلك») → textarea «ماذا سلّمت؟» | «كيف قُضيت الحاجة؟» (max 3000; helper «بكلماتك: لمن وصلت، وكيف، وما بقي إن بقي شيء.» | «بكلماتك: من ساعد، وماذا جرى، وما بقي إن بقي شيء.»; < 10 «اكتب سطرًا على الأقل، ولو مختصرًا.») → date «تاريخ التسليم» | «متى؟» (≤ today) → «رقم الإيصال (إن وُجد)» (max 60; helper «كلمتك تكفي — لا صور لأهل الحالة أبدًا.») → primary «أرسل تقرير التسليم» + text «احفظه مسودّة» + «حُفظت المسودّة على هذا الجهاز» | «هذا الجهاز لا يسمح بحفظ المسودّة».
- Context: «من يقرأ هذا التقرير؟» / «اللجنة والمدقّق والإدارة فقط. يظهر في السجل سطرًا واحدًا: «تقرير تسليم · موثّقة»، بلا تفاصيل.» + Ayah (النساء 58).
- Errors: «لست متصلًا الآن. ما كتبته محفوظ على هذا الجهاز — أرسله حين يعود الاتصال.» · «ما قدرنا نرسل التقرير — جرّب مرة ثانية. ما كتبته محفوظ على هذا الجهاز.» · «تغيّرت حالة هذا التقرير. ارجع إلى ضماناتي وتأكّد.» Load failed «لم تصلنا الصفحة» / «تأكّد من اتصالك. إن كتبت مسودّة فهي محفوظة على جهازك.»; loading a11y «نفتح التقرير».

## 22. `/guarantor/cases/:id/outcome` (`Z`) — «تقرير الأثر», hideTabs
Allowed: RESOLVED. Chip «سُلّمت · موثّقة» + title → textarea «ماذا تغيّر لأهل الحالة؟» (helper «اكتب ما تغيّر في حياتهم، لا ما دفعناه. لا أسماء ولا أماكن دقيقة.») → preview «هكذا تظهر في أرشيف المكتملة» (card: month · months + gold «مكتملة»; title 21; text or «ما تكتبه يظهر هنا.»; «مرجع الإثبات: …») → give «أتممنا الحالة» + «احفظه مسودّة» + 13 faint «تراجعه اللجنة قبل نشره في الأرشيف.» API `POST cases/{id}/outcome-report` → `/cases/:id/complete`.

## 23. `/cases/:id/complete` (`Ju`) — completion ceremony, no shell
surface-green (completion `#1C2A21`), centred, gap28, safe-area top ≥ 40, bottom ≥ 28. Sunbula Seal 236, 7 grains growing → (900 ms, *rise-in*) 15 muted «اكتملت الحالة» → h1 display medium 38/1.5 «بفضل الله ثم بوحدتكم» → 16/1.9 muted «${title}. وصلت الأمانة لأهلها، وكتب الضامن ما تغيّر.» → stats «المدّة» / «ساهم» / «مرجع الإثبات» → Ayah (البقرة 261) 18 → primary «اقرأ القصة» | «إلى الأرشيف» + secondary lg «العودة للرئيسية». Loading a11y «نفتح الصفحة»; failed «لم تصلنا الصفحة.» + «جرّب مرة ثانية». Not CLOSED → `/home`.

## 24. `/committee` (`$l`, 9023) — tab «اللجنة» (COMMITTEE, ADMIN)
- **API:** `GET cases`, `cases/delivery-follow-up`, `cases/changes`, `contributions/awaiting-confirmation`, `cases/outcome-stories`.
- h1 display bold 24 «مراجعة اللجنة» + 14 faint «${n} حالات بانتظار المراجعة».
- Sections: «تعديلات تنتظر قراركم» / «يبقى النص الذي قيّمتموه منشورًا حتى تعتمدوا الجديد.» (rows → «قارنه» | «أنت ضامنها») · «مساهمات الضامنين لحالاتهم» / «الضامن لا يؤكّد مساهمته بنفسه. تحقّق منها معه أو من كشف الحساب، ثم أكّدها.» (confirm rows, label «أكّدتها اللجنة») · «قصص أثر بانتظار النشر» / «اقرأها قبل الدائرة: لا اسم، ولا مبلغ، ولا ما يكشف أهل الحالة.» (rows «كتبها ${name} · ${xs}» → «اقرأها» | «أنت ضامنها») · «متابعة التسليم» / «حالات اكتمل تمويلها ولم يصل تقرير تسليمها بعد — اطمئنّوا على الضامن برفق، بلا استعجال.» («منذ ${n} أيام|يومًا», «الضامن: ${name}[ — تجاوز 14 يومًا، والمساهمات لحالاته متوقفة حتى يُوثّق.]») · «بانتظار المراجعة» (cards: «وصلت ${xs}» | «قيد المراجعة», «الضامن: …», lock «يطلب فكّ رقبة»; empty «لا حالات بانتظار المراجعة» / «حين تصل حالة جديدة من ضامن، تظهر هنا.»).
- Context: «للجنة فقط — هنا وحدها تظهر الهويات كاملة. كل ما تراه أمانة عندك.»

## 25. `/committee/cases/:id` (`ou`, 9202)
- **API:** `GET cases/{id}`, `GET cases/{id}/emergency`; writes: score, status, emergency flag/approve, demote-focus.
- h1 «مراجعة حالة» + «كل ما تراه أمانة عندك.»; link «سجل التعديلات»; pill «وصلت اليوم» | «وصلت أمس» | «وصلت منذ ${n} يومًا».
- Hero: beneficiary name 20 · «${address} · ${category}» · «المطلوب» «${amount} د.ل» · emergency box «يطلب الضامن أن تُعامل حالةَ فكّ رقبة.[ الموعد الحرج: d month.]» · «ما يقرؤه الأعضاء[ · أفراد الأسرة: n]» · «صلة الضامن بأهل الحالة» · «وصف الحاجة» · «الإثباتات» · «تقرير التسليم» + «سُلّمت في … · إيصال رقم …» · guarantor + «تعارض مصالح» | «لا تعارض مصالح».
- Emergency: lock «فكّ رقبة» + «${n} من ${m} موافقات» + emergency «وافق على التصعيد»; or «علّمها فكّ رقبة» → placeholder «سبب التصعيد — ما الذي يجعل هذه حالة فكّ رقبة؟» + «تأكيد التصعيد» / «تراجع»; errors «ما قدرنا نسجّل التصعيد — جرّب مرة ثانية.» / «ما قدرنا نسجّل موافقتك — جرّب مرة ثانية.»
- Decision (scored, UNDER_REVIEW): «قرار اللجنة» · «سجلّ القرار — المسوّغ» (placeholder «حاجة موثّقة بتقدير مقاول، موعد حرج قبل الشتاء، وضامن معروف بلا تعارض. أولوية واضحة.») · «المسوّغ إلزامي — يُحفظ في سجل قرارات اللجنة.» · primary «اعتمد» · tertiary «أعد للضامن لاستكمال النواقص» · error «ما قدرنا نحفظ القرار — جرّب مرة ثانية.»
- APPROVED network: «هذه الحالة على لوحة الشبكة: تصل العروض لضامنها وحده، ولا تدخل الطابور ولا تُنشر حالةَ تركيز.» APPROVED: «نشر كحالة تركيز» with the three focus messages, «أنزل حالة التركيز الحالية», «انشر كحالة تركيز» and errors (see bundle-notes §committee).
- FOCUS: «التسليم» — «جُمع ${c} من ${t} د.ل — ${pct}%» + «تنتقل الحالة تلقائيًا إلى التسليم حين يكتمل تمويلها بتأكيد الضامن. ثم تنشر اللجنة حالة التركيز التالية بقرار منفصل.» | «حالة بلا مبلغ محدّد — تنقلها اللجنة إلى التسليم حين تكتمل احتياجاتها.» + «انقل إلى التسليم» («ما قدرنا ننقل الحالة — جرّب مرة ثانية.»)
- Context «ورقة التقييم» + «للجنة فقط»: axes (1–5, default 3) «شدّة الحاجة» «الاستعجال» «إمكانية الإتمام» «غياب البدائل» «التمكين» with hints; «متوسّطك»; guarantor «مُستبعَد — ضامن الحالة»; primary «اعتمد التقييم»; 409 «عدّل الضامن الحالة بعد أن فتحتها. هذا نصّها الجديد: اقرأه، ثم قرّر.»; error «ما قدرنا نحفظ التقييم — قد تكون أنت ضامن هذه الحالة.»; «آخر تقييم — ${date} · المتوسط المسجَّل ${x}».

## 26. `/committee/cases/:id/change` (`Dc`, 5865) and `/committee/cases/:id/story` (`du`, 9957)
Full copy in `docs/_notes/bundle-notes.md` §"/committee/cases/:id/change" and §"/committee/cases/:id/story" (diff rows «الآن/المقترح», «قبل/بعد», status chips «ينتظر قراركم» «اعتُمد» «لم يُعتمد» «لم يُنظر فيه» «قبل التقييم», buttons «اعتمد التعديل» «لا نعتمده» «أرجعه للضامن»; story «ما كتبه الضامن», «ما تقرؤه الدائرة», «انشر القصة», rules «قبل أن تنشر», published «نُشرت القصة»).

## 27. `/admin` (`vd`, 12358) — ADMIN only
Full copy in `docs/_notes/bundle-notes.md` §"/admin": «الإدارة» / «الدعوات وأعضاء الدائرة وأدوارهم.», invite card «ادعُ عضوًا جديدًا» / «أنشئ رابط دعوة», invites list, members list with «الأدوار» «رابط كلمة سرّ جديدة» «إيقاف مؤقت» «إخراج من الدائرة» «إعادة تفعيل», and the four sheets. Not reachable by the captured account (MEMBER + COMMITTEE).
