// Read-only guard: blocks every write to the API except the auth calls needed
// to sign in and keep the session alive. Logout is blocked too (it would end
// the saved session).
const ALLOWED_WRITES = [/\/api\/v1\/auth\/login$/, /\/api\/v1\/auth\/refresh$/];

export async function installGuard(context, { allowLogin = false } = {}) {
  const blocked = [];
  await context.route('**/api/v1/**', async (route) => {
    const req = route.request();
    const url = new URL(req.url());
    if (req.method() === 'GET' || req.method() === 'HEAD' || req.method() === 'OPTIONS') return route.continue().catch(() => {});
    const ok = ALLOWED_WRITES.some((re) => re.test(url.pathname)) &&
      (allowLogin || !url.pathname.endsWith('/auth/login'));
    if (ok) return route.continue().catch(() => {});
    blocked.push(`${req.method()} ${url.pathname}`);
    console.warn(`[guard] BLOCKED ${req.method()} ${url.pathname}`);
    return route.fulfill({ status: 403, contentType: 'application/json', body: '{"error":"blocked by read-only discovery guard"}' }).catch(() => {});
  });
  // Web push subscription is a write too.
  await context.addInitScript(() => {
    try { Object.defineProperty(window, 'PushManager', { value: undefined }); } catch {}
  });
  return blocked;
}
