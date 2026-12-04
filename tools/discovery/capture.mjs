// Read-only screen + API capture of https://infaaq.ly at iPhone 15 Pro size.
// - Uses the session saved by login.mjs (.auth/state.json, git-ignored).
// - The guard blocks every non-GET API call (403), so nothing is written.
// - Never clicks a button that submits, confirms, signs, offers or marks read.
// Output: screens/<route>/<theme>[-state].png, api-samples/*.json (sanitized).
import { chromium } from 'playwright';
import fs from 'node:fs';
import path from 'node:path';
import { installGuard } from './guard.mjs';

const BASE = 'https://infaaq.ly';
const HERE = path.dirname(new URL(import.meta.url).pathname);
const STATE = path.join(HERE, '.auth/state.json');
const SCREENS = path.join(HERE, 'screens');
const SAMPLES = path.join(HERE, 'api-samples');
fs.mkdirSync(SCREENS, { recursive: true });
fs.mkdirSync(SAMPLES, { recursive: true });

const DEVICE = {
  viewport: { width: 393, height: 852 }, deviceScaleFactor: 3, isMobile: true, hasTouch: true,
  userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.5 Mobile/15E148 Safari/604.1',
  locale: 'ar-LY', timezoneId: 'Africa/Tripoli', serviceWorkers: 'block',
};

// ---------- sanitizing ----------
const MASK_KEYS = /(name|username|phone|iban|account|holder|address|token|email|confirmer.*name)$/i;
const AMOUNT_KEYS = /(amount|target|total|sum|balance|collected|remaining|gave|value)$/i;
const TEXT_KEYS = /^(title|summary|caseSummary|body|description|story|outcomeStory|notes|offerText|need|relation|familyDescription|reason|comment|text|items|bankName|message|deliveryNotes|outcomeNotes)$/i;
const REF_KEYS = /(referenceCode|reference|receiptNumber)$/i;
function sanitize(v, key = '') {
  if (Array.isArray(v)) return v.map((x) => sanitize(x, key));
  if (v && typeof v === 'object') return Object.fromEntries(Object.entries(v).map(([k, x]) => [k, sanitize(x, k)]));
  if (v === null || typeof v === 'boolean') return v;
  if (typeof v === 'number') return AMOUNT_KEYS.test(key) ? 1000 : v;
  if (typeof v === 'string') {
    if (/^(id|.*Id|status|state|track|kind|method|category|role|roles|confirmer|confirmAs|createdAt|updatedAt|.*At|.*On|month|cycle.*)$/.test(key)) return v;
    if (REF_KEYS.test(key)) return v.replace(/[A-Z0-9]/g, (c) => (/\d/.test(c) ? '0' : 'X'));
    if (MASK_KEYS.test(key)) return `«${key}»`;
    if (AMOUNT_KEYS.test(key)) return '1000';
    if (TEXT_KEYS.test(key)) return `«${key} — ${v.length} حرفًا»`;
    if (/^\+?\d[\d\s-]{7,}$/.test(v) || /^LY\d{2}/.test(v)) return '«masked»';
    if (/^eyJ|^[A-Za-z0-9_-]{32,}$/.test(v)) return '«token»';
    return v;
  }
  return v;
}
const templ = (p) => p.replace(/\/[0-9a-f]{8}-[0-9a-f-]{27,}/gi, '/{id}').replace(/\/\d+(?=\/|$)/g, '/{id}');
const samples = new Map();
function record(page) {
  page.on('response', async (res) => {
    const req = res.request();
    const u = new URL(res.url());
    if (!u.pathname.startsWith('/api/v1/') || req.method() !== 'GET' || !res.ok()) return;
    let json; try { json = await res.json(); } catch { return; }
    const key = `GET ${templ(u.pathname)}`;
    lastJson.set(u.pathname, json);
    const prev = samples.get(key);
    const size = JSON.stringify(json).length;
    if (!prev || size > prev.size) {
      samples.set(key, { size, status: res.status(), body: sanitize(json) });
      const file = key.replace(/^GET \/api\/v1\//, '').replace(/[{}]/g, '').replace(/\//g, '_') || 'root';
      fs.writeFileSync(path.join(SAMPLES, `${file}.json`), JSON.stringify({ request: key, status: res.status(), body: sanitize(json) }, null, 2));
    }
  });
}
const lastJson = new Map();

// ---------- helpers ----------
const slug = (r) => (r === '/' ? 'root' : r.replace(/^\//, '').replace(/[/:]/g, '_'));
async function settle(page, ms = 900) {
  await page.waitForLoadState('load').catch(() => {});
  await page.waitForFunction(() => !document.querySelector('.skeleton'), null, { timeout: 30000 }).catch(() => {});
  await page.waitForTimeout(ms);
}
const failures = [];
async function shot(page, name, theme, state = '') {
  const dir = path.join(SCREENS, name);
  fs.mkdirSync(dir, { recursive: true });
  const base = path.join(dir, `${theme}${state ? '-' + state : ''}`);
  try {
    await page.evaluate(() => Promise.race([document.fonts.ready, new Promise((r) => setTimeout(r, 15000))])).catch(() => {});
    await page.screenshot({ path: `${base}.png`, animations: 'disabled', timeout: 90_000 });
    await page.screenshot({ path: `${base}-full.png`, fullPage: true, animations: 'disabled', timeout: 90_000 });
    console.log('  📸', path.relative(HERE, base) + '.png', '←', new URL(page.url()).pathname + new URL(page.url()).hash);
  } catch (e) {
    failures.push(`${name}/${theme}${state ? '-' + state : ''}: ${e.message.split('\n')[0]}`);
    console.warn('  ✗', name, theme, state, e.message.split('\n')[0]);
  }
}
const done = (name, theme, state = '') => fs.existsSync(path.join(SCREENS, name, `${theme}${state ? '-' + state : ''}.png`));
async function visit(page, route, name, theme, state = '', { force = false } = {}) {
  name = name ?? slug(route);
  if (!force && done(name, theme, state)) { console.log('  · skip', name, theme, state); return false; }
  try {
    await page.goto(BASE + route, { waitUntil: 'domcontentloaded', timeout: 90_000 });
    await settle(page);
  } catch (e) { failures.push(`${route} ${theme}: ${e.message.split('\n')[0]}`); console.warn('  ✗ goto', route, e.message.split('\n')[0]); return false; }
  await shot(page, name, theme, state);
  return true;
}
async function spaNav(page, route) {
  await page.evaluate((r) => { history.pushState({}, '', r); dispatchEvent(new PopStateEvent('popstate')); }, route);
  await settle(page, 1200);
}
// Clicks a button/link only if its exact text is in this allow-list of non-writing UI.
const SAFE_CLICKS = new Set(['سجّل مساهمتك', 'سجّل مساهمة أخرى', 'أقدر أعاون', 'اقرأ الميثاق', 'التالي', 'ادخل']);
async function clickText(page, text) {
  if (!SAFE_CLICKS.has(text)) throw new Error('not in safe list: ' + text);
  const el = page.getByRole('button', { name: text, exact: true }).first();
  if (!(await el.isVisible().catch(() => false))) return false;
  await el.click(); await page.waitForTimeout(900); return true;
}
const closeSheet = (page) => page.keyboard.press('Escape').then(() => page.waitForTimeout(500));

// ---------- run ----------
// The site rotates the refresh cookie on every /auth/refresh, so the signed-in part uses ONE context and
// ONE full page load per theme, moves between routes client-side, and writes the rotated cookie back to
// .auth/state.json after every screen.
const LOGIN = process.argv.includes('--login');
const browser = await chromium.launch({ headless: !LOGIN });
const blockedAll = [];
let caseIds = [];
const persist = (ctx) => ctx.storageState({ path: STATE }).then(() => fs.chmodSync(STATE, 0o600)).catch(() => {});

for (const theme of ['light', 'dark']) {
  console.log(`\n=== public · ${theme} ===`);
  const ctx = await browser.newContext({ ...DEVICE, colorScheme: theme });
  blockedAll.push(await installGuard(ctx));
  await ctx.addInitScript((t) => { try { localStorage.setItem('infaq:theme', t); } catch {} }, theme);
  const page = await ctx.newPage(); record(page);
  await visit(page, '/login', 'login', theme, '', { force: true });
  await clickText(page, 'ادخل'); // empty submit → client-side message (login POST is blocked anyway)
  await shot(page, 'login', theme, 'validation');
  await visit(page, '/join/invalid-token-for-capture', 'join_token', theme, 'invalid');
  await visit(page, '/register/invalid-token-for-capture', 'register_token', theme, 'invalid');
  await visit(page, '/reset/invalid-token-for-capture', 'reset_token', theme, 'invalid');
  await ctx.close();
}

// --login: you sign in yourself in this (visible) window and capture continues in the same tab —
// no cookie handoff, so no extra refresh. Otherwise reuse .auth/state.json.
const ctx = await browser.newContext(LOGIN ? { ...DEVICE } : { ...DEVICE, storageState: STATE });
blockedAll.push(await installGuard(ctx, { allowLogin: LOGIN }));
const page = await ctx.newPage(); record(page);

async function go(route, name, theme, state = '', { force = false } = {}) {
  if (!force && done(name ?? slug(route), theme, state)) { console.log('  · skip', name ?? slug(route), theme, state); return; }
  await spaNav(page, route);
  if (new URL(page.url()).pathname === '/login') throw new Error('Session expired — run `node login.mjs` again.');
  if (route.split('#')[0] !== new URL(page.url()).pathname) console.log('    (redirected to', new URL(page.url()).pathname + ')');
  await shot(page, name ?? slug(route), theme, state);
  await persist(ctx);
}

// Exactly ONE full page load for the whole signed-in run, and we wait for its refresh to finish.
if (LOGIN) {
  await page.goto(BASE + '/login', { waitUntil: 'domcontentloaded', timeout: 120_000 });
  console.log('Sign in in the browser window (10 min max)…');
  await page.waitForURL((u) => !/^\/(login)?$/.test(u.pathname), { timeout: 10 * 60_000 });
  console.log('Signed in — capturing in this tab.');
} else {
  await page.goto(BASE + '/home', { waitUntil: 'domcontentloaded', timeout: 120_000 });
}
await page.waitForResponse((r) => r.url().endsWith('/api/v1/users/me'), { timeout: 60_000 }).catch(() => {});
await settle(page);
if (new URL(page.url()).pathname === '/login') throw new Error('Session expired — run `node login.mjs` again.');
await persist(ctx);

for (const theme of ['light', 'dark']) {
  console.log(`\n=== signed in · ${theme} ===`);
  // Same as the app's own toggle (ka): store, set data-theme, notify subscribers.
  await page.emulateMedia({ colorScheme: theme });
  await page.evaluate((t) => {
    localStorage.setItem('infaq:theme', t); localStorage.setItem('infaq:push-ask-dismissed', 'true');
    document.documentElement.dataset.theme = t; dispatchEvent(new Event('infaq:theme-change'));
  }, theme);
  await go('/home', 'home', theme, '', { force: true });
  const me = lastJson.get('/api/v1/users/me') ?? {};
  const roles = me.roles ?? [];
  console.log('  roles:', roles.join(','));
  if (await clickText(page, 'سجّل مساهمتك') || await clickText(page, 'سجّل مساهمة أخرى')) {
    await shot(page, 'home', theme, 'sheet-contribution'); await closeSheet(page);
  }
  await page.evaluate(() => { localStorage.removeItem('infaq:push-ask-dismissed'); dispatchEvent(new Event('infaq:reminder-prompt')); });
  await page.waitForTimeout(1200);
  await shot(page, 'home', theme, 'prompt-install');
  await closeSheet(page);
  await page.evaluate(() => localStorage.setItem('infaq:push-ask-dismissed', 'true'));

  for (const r of ['/cases', '/cases/done', '/ledger', '/notifications', '/guarantor', '/onboarding', '/charter', '/complete-profile']) await go(r, null, theme);
  await go('/cases/network', null, theme, '', { force: true });
  if (await clickText(page, 'أقدر أعاون')) { await shot(page, 'cases_network', theme, 'sheet-offer'); await closeSheet(page); }
  await go('/me', null, theme, '', { force: true });
  if (await clickText(page, 'اقرأ الميثاق')) { await shot(page, 'me', theme, 'sheet-charter'); await closeSheet(page); }
  await go('/me#contributions', 'me', theme, 'contributions');
  await go('/cases/new', 'cases_new', theme, '', { force: true });
  if (await clickText(page, 'التالي')) await shot(page, 'cases_new', theme, 'validation');

  if (theme === 'light') {
    const list = lastJson.get('/api/v1/cases') ?? [];
    const seen = new Set();
    for (const c of Array.isArray(list) ? list : list.items ?? []) {
      const k = `${c.status}-${c.track ?? ''}`;
      if (!seen.has(k)) { seen.add(k); caseIds.push({ id: c.id, k, mine: c.guarantorUsername === me.username }); }
    }
    console.log('  cases:', caseIds.map((c) => c.k).join(' ') || '(none)');
  }
  for (const c of caseIds) {
    await go(`/cases/${c.id}`, `cases_id_${c.k}`, theme);
    if (c.mine) await go(`/cases/${c.id}/edit`, `cases_id_edit_${c.k}`, theme);
    if (c.k.startsWith('CLOSED')) await go(`/cases/${c.id}/complete`, 'cases_id_complete', theme);
    if (roles.includes('COMMITTEE') || roles.includes('ADMIN')) await go(`/committee/cases/${c.id}`, `committee_cases_id_${c.k}`, theme);
  }
  if (roles.includes('COMMITTEE') || roles.includes('ADMIN')) await go('/committee', null, theme);
  if (roles.includes('ADMIN')) await go('/admin', null, theme);

  // States. Loading: API held for 6 s. Error: API answers 500. Offline: network switched off. Auth calls pass.
  const held = async (r) => { if (/\/auth\//.test(r.request().url())) return r.fallback().catch(() => {}); await new Promise((x) => setTimeout(x, 6000)); r.fallback().catch(() => {}); };
  const fail = (r) => (/\/auth\//.test(r.request().url()) ? r.fallback() : r.fulfill({ status: 500, body: '{}' })).catch(() => {});
  for (const r of ['/home', '/cases', '/ledger', '/guarantor', '/me', '/notifications']) {
    await spaNav(page, '/onboarding');
    await page.route('**/api/v1/**', held);
    await page.evaluate((x) => { history.pushState({}, '', x); dispatchEvent(new PopStateEvent('popstate')); }, r);
    await page.waitForTimeout(500);
    await shot(page, slug(r), theme, 'loading');
    await page.waitForTimeout(6500);
    await page.unroute('**/api/v1/**', held);
  }
  for (const r of ['/home', '/cases', '/ledger', '/guarantor', '/me', '/notifications']) {
    await spaNav(page, '/onboarding');
    await page.route('**/api/v1/**', fail);
    await spaNav(page, r);
    await shot(page, slug(r), theme, 'error');
    await page.unroute('**/api/v1/**', fail);
  }
  for (const r of ['/home', '/cases', '/ledger', '/guarantor']) {
    await spaNav(page, '/onboarding');
    await ctx.setOffline(true);
    await page.evaluate(() => dispatchEvent(new Event('offline')));
    await spaNav(page, r);
    await shot(page, slug(r), theme, 'offline');
    await ctx.setOffline(false);
    await page.evaluate(() => dispatchEvent(new Event('online')));
    await page.waitForTimeout(1500);
  }
  await persist(ctx);
}
await ctx.close();
await browser.close();

for (const [key, s] of samples) {
  const file = key.replace(/^GET \/api\/v1\//, '').replace(/[{}]/g, '').replace(/\//g, '_') || 'root';
  fs.writeFileSync(path.join(SAMPLES, `${file}.json`), JSON.stringify({ request: key, status: s.status, body: s.body }, null, 2));
}
if (failures.length) console.log('\nFailures:\n  ' + failures.join('\n  '));
console.log(`\nSaved ${samples.size} API samples. Blocked writes: ${blockedAll.flat().length ? [...new Set(blockedAll.flat())].join(', ') : 'none'}`);
