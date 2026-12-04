// Exports the web app's inline SVGs (logo, Sunbula, icons) to assets/svg/ by running the bundle's own
// component functions against a tiny JSX-to-string stub. Offline: reads bundle/app.js only.
import fs from 'node:fs';
import path from 'node:path';

const HERE = path.dirname(new URL(import.meta.url).pathname);
const SRC = fs.readFileSync(path.join(HERE, 'bundle/app.js'), 'utf8').split('\n');
const OUT = path.join(HERE, 'assets/svg');
fs.mkdirSync(path.join(OUT, 'icons'), { recursive: true });

// JSX stub → markup string. Components are called; fragments flatten.
const attr = (k) => ({ className: 'class', strokeWidth: 'stroke-width', strokeLinecap: 'stroke-linecap', strokeLinejoin: 'stroke-linejoin',
  fillRule: 'fill-rule', clipRule: 'clip-rule', clipPath: 'clip-path', strokeDasharray: 'stroke-dasharray', strokeOpacity: 'stroke-opacity',
  fillOpacity: 'fill-opacity', vectorEffect: 'vector-effect', xlinkHref: 'href' }[k] ?? k);
const FRAG = Symbol('frag');
function h(type, props = {}) {
  if (typeof type === 'function') return type(props);
  const kids = [].concat(props.children ?? []).flat(Infinity).filter((c) => c !== false && c != null && c !== true).join('');
  if (type === FRAG) return kids;
  if (typeof type !== 'string') return kids;
  const a = Object.entries(props).filter(([k, v]) => k !== 'children' && k !== 'key' && k !== 'style' && !k.startsWith('on') && !k.startsWith('aria') && v !== undefined && v !== false && typeof v !== 'object' && typeof v !== 'function')
    .map(([k, v]) => ` ${attr(k)}="${String(v).replace(/"/g, '&quot;')}"`).join('');
  return `<${type}${a}>${kids}</${type}>`;
}
const L = { jsx: h, jsxs: h, Fragment: FRAG };

// Top-level blocks by start line: "function X(" … up to the next top-level line.
function block(start) {
  let end = start + 1;
  while (end < SRC.length && !/^(function |var |let |const |[A-Za-z_$][\w$]*\(|\}\s*$)/.test(SRC[end])) end++;
  if (/^\}\s*$/.test(SRC[end])) end++;
  return SRC.slice(start, end).join('\n');
}
const fnLine = (name) => SRC.findIndex((l) => l.startsWith(`function ${name}(`));
const any = new Proxy(function () { return ''; }, { get: (_, k) => (k === Symbol.toPrimitive ? () => '' : any), apply: () => '' });
const React = { useId: () => 'x', useMemo: (f) => f(), useState: (v) => [typeof v === 'function' ? v() : v, () => {}], useEffect() {}, useRef: () => ({ current: null }), useCallback: (f) => f, useLayoutEffect() {} };

const scope = { L, _: React, T: (...c) => c.filter(Boolean).join(' ') };
// Value of a top-level `var NAME = <expr>` (or `  NAME = <expr>` inside a var list): scan to the , or ; at depth 0.
function constExpr(name) {
  const i = SRC.findIndex((l) => l.startsWith(`var ${name} = `) || l.startsWith(`  ${name} = `));
  if (i < 0) return undefined;
  const text = SRC.slice(i, i + 400).join('\n');
  let j = text.indexOf(' = ') + 3, depth = 0, q = null;
  for (; j < text.length; j++) {
    const c = text[j];
    if (q) { if (c === '\\') j++; else if (c === q) q = null; continue; }
    if (c === '`' || c === '"' || c === "'") q = c;
    else if ('([{'.includes(c)) depth++;
    else if (')]}'.includes(c)) depth--;
    else if ((c === ',' || c === ';') && depth === 0) break;
  }
  return text.slice(text.indexOf(' = ') + 3, j);
}
function load(name) {
  if (name in scope) return scope[name];
  const i = fnLine(name);
  if (i < 0) {
    const expr = constExpr(name);
    if (expr === undefined) return undefined;
    scope[name] = new Function('scope', `with (scope) { return (${expr}); }`)(new Proxy(scope, { has: () => true, get: (t, k) => (k === Symbol.unscopables ? undefined : k in t ? t[k] : (load(k) ?? (globalThis[k] !== undefined ? globalThis[k] : any))) }));
    return scope[name];
  }
  const fn = new Function('scope', `with (scope) { ${block(i)}\n return ${name}; }`);
  scope[name] = fn(new Proxy(scope, { has: () => true, get: (t, k) => (k === Symbol.unscopables ? undefined : k in t ? t[k] : (load(k) ?? (globalThis[k] !== undefined ? globalThis[k] : any))) }));
  return scope[name];
}
// The base icon set is a `var Na = …, Pa = …` block that follows function Ma.
{
  const s = fnLine('Ma');
  let e = SRC.findIndex((l, i) => i > s && /^\s+Ka = 120,/.test(l));
  const v = SRC.findIndex((l, i) => i > s && l.startsWith('var Na = '));
  const src = block(s) + '\n' + SRC.slice(v, e).join('\n').replace(/,\s*$/, ';');
  const names = ['Ma', 'Na', 'Pa', 'Fa', 'Ia', 'La', 'Ra', 'za', 'Ba', 'Va', 'Ha', 'Ua', 'Wa', 'Ga'];
  const got = new Function('scope', `with (scope) { ${src}\n return {${names.join(',')}}; }`)(new Proxy(scope, { has: () => true, get: (t, k) => (k === Symbol.unscopables ? undefined : k in t ? t[k] : globalThis[k] ?? any) }));
  Object.assign(scope, got);
}

const wrap = (svg) => (svg.includes('xmlns') ? svg : svg.replace('<svg', '<svg xmlns="http://www.w3.org/2000/svg"'));
const write = (file, svg) => { fs.writeFileSync(path.join(OUT, file), wrap(svg) + '\n'); console.log('  ', file, svg.length, 'bytes'); };
const icon = (file, comp, props = {}) => {
  try {
    const f = load(comp);
    const out = typeof f === 'function' ? f({ size: 24, ...props }) : '';
    if (!out || !out.startsWith('<svg')) throw new Error('no svg');
    write(`icons/${file}.svg`, out);
  } catch (e) { console.warn('  ✗', file, comp, e.message); }
};

// Base 24-grid icons (stroke 1.8, currentColor).
for (const [f, c] of Object.entries({ plus: 'Na', close: 'Pa', check: 'Fa', lock: 'Ia', copy: 'La', phone: 'Ra', calendar: 'za', refresh: 'Ba',
  chevron: 'Va', bell: 'Ha', share: 'Ua', briefcase: 'Wa', stethoscope: 'Ga' })) icon(f, c);
// Nav icons (fo base), password eye, hold-button icons.
for (const [f, c] of Object.entries({ 'tab-home': 'po', 'tab-cases': 'mo', 'tab-ledger': 'ho', 'tab-committee': 'go', 'tab-me': '_o', 'tab-guarantees': 'zo',
  'hold-key': 'Fi', 'hold-lock': 'Ii', 'hold-check': 'Li' })) icon(f, c, { className: '' });
icon('eye', 'bi', { open: false });
icon('eye-off', 'bi', { open: true });
icon('theme-sun', 'Bo', { dark: true });
icon('theme-moon', 'Bo', { dark: false });

// Brand: logo symbol (themed = logo-body colour, reversed = spine-ink), Sunbula at 0, 3.5 and 7 grains, mini row.
// Light-theme colours baked in (tokens noted in DESIGN_SPEC.md); the app recolours at runtime.
const css = (s) => s.replace(/var\(--logo-body\)/g, '#22432F').replace(/var\(--spine-ink\)/g, '#F6EFE3').replace(/var\(--gold\)/g, '#C08A2D').replace(/var\(--stem\)/g, '#22432F').replace(/var\(--grain-empty\)/g, '#958668');
try { write('logo-symbol.svg', css(load('Pr')({ height: 428, variant: 'themed' }))); } catch (e) { console.warn('  ✗ logo', e.message); }
try { write('logo-symbol-reversed.svg', css(load('Pr')({ height: 428, variant: 'reversed' }))); } catch (e) { console.warn('  ✗ logo reversed', e.message); }
for (const n of [0, 3.5, 7]) { try { write(`sunbula-${n}.svg`, css(load('sa')({ width: 200, filled: n }))); } catch (e) { console.warn('  ✗ sunbula', n, e.message); } }
try { write('sunbula-mini-row-3.svg', css(load('la')({ filled: 3 }))); } catch (e) { console.warn('  ✗ mini row', e.message); }
try { write('grain.svg', css(load('$o')({ size: 20 }))); } catch (e) { console.warn('  ✗ grain', e.message); }
// Contribution-method / ledger icons (As with ks paths).
for (const k of ['bank', 'cash', 'inkind', 'report']) icon(`method-${k}`, 'As', { kind: k });
// Empty-state single grain + stem (Qo icon) is drawn inline; grain.svg + a 3pt stem reproduce it.
