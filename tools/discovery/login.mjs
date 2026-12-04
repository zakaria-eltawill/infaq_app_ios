// Opens a visible browser at the login page. YOU type your credentials.
// Once the app leaves /login (or /), the session cookies are saved to
// .auth/state.json (git-ignored). Nothing is typed by this script.
import { chromium, devices } from 'playwright';
import { installGuard } from './guard.mjs';
import fs from 'node:fs';

const OUT = new URL('./.auth/state.json', import.meta.url).pathname;
fs.mkdirSync(new URL('./.auth/', import.meta.url).pathname, { recursive: true });

const browser = await chromium.launch({ headless: false });
const context = await browser.newContext({ ...devices['iPhone 15 Pro'], locale: 'ar-LY' });
await installGuard(context, { allowLogin: true });
const page = await context.newPage();
await page.goto('https://infaaq.ly/login');
console.log('Waiting for you to sign in in the browser window (10 min max)…');
await page.waitForURL((u) => !/\/login$|\/$/.test(u.pathname), { timeout: 10 * 60_000 });
await page.waitForLoadState('networkidle').catch(() => {});
await context.storageState({ path: OUT });
fs.chmodSync(OUT, 0o600);
console.log('Signed in, landed on', new URL(page.url()).pathname, '— session saved. Closing in 3 s.');
await page.waitForTimeout(3000);
await browser.close();
