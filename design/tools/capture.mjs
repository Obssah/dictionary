// Saves every screen to docs/assets/screens and checks each one for clipped text, small touch targets,
// content outside the phone, and covered buttons. Usage: node design/tools/capture.mjs [output folder]
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';
import { mkdirSync } from 'node:fs';
const { chromium } = createRequire(import.meta.url)('playwright');
const page0 = new URL('../screens/index.html', import.meta.url).href;
const out = process.argv[2] || fileURLToPath(new URL('../../docs/assets/screens', import.meta.url));
mkdirSync(out, { recursive: true });
const browser = await chromium.launch();
const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2 });
const probe = await ctx.newPage();
const errors = [];
probe.on('pageerror', (e) => errors.push(`script: ${e.message}`));
await probe.goto(page0);
const { ids, dark } = await probe.evaluate(() => ({ ids: SCREENS.map((s) => s.id), dark: DARK }));
const broken = await probe.evaluate(() => SCREENS.flatMap((s) => [...s.html('light').matchAll(/data-go="([^"]+)"/g)].filter((m) => !SCREENS.some((x) => x.id === m[1])).map((m) => `${s.id} -> ${m[1]}`)));
errors.push(...broken.map((b) => `link: ${b}`));
const reach = await probe.evaluate(() => { const seen = new Set(['splash']); for (const id of seen) for (const m of SCREENS.find((s) => s.id === id).html('light').matchAll(/data-go="([^"]+)"/g)) seen.add(m[1]); return SCREENS.map((s) => s.id).filter((i) => !seen.has(i)); });
if (reach.length) console.log('not reachable by tapping:', reach.join(', '));
const jobs = [...ids.flatMap((id, i) => ['light', 'dark'].map((theme) => ({ id, theme, n: String(i + 1).padStart(2, '0') })))];
const work = async () => {
  const p = await ctx.newPage();
  for (let j; (j = jobs.shift());) {
    await p.goto('about:blank');
    await p.goto(`${page0}?bare=1&theme=${j.theme}#${j.id}`);
    await p.evaluate(() => document.fonts.ready);
    const found = await p.evaluate(() => {
      const bad = [], name = (e) => `${e.tagName.toLowerCase()}.${e.className?.baseVal ?? e.className} "${(e.getAttribute('aria-label') || e.textContent || '').trim().slice(0, 30)}"`;
      const main = document.querySelector('.main');
      if (main && main.scrollHeight > main.clientHeight + 1) bad.push(`scrolls ${main.scrollHeight - main.clientHeight}px`);
      for (const e of document.querySelectorAll('.screen *')) {
        if (e.closest('svg') && e.tagName !== 'svg') continue;
        const r = e.getBoundingClientRect();
        if (!r.width) continue;
        if (r.left < -0.5 || r.right > 390.5) bad.push(`outside: ${name(e)}`);
        if (e.tagName === 'BUTTON') {
          if (r.width < 43.5 || r.height < 43.5) bad.push(`small ${r.width.toFixed()}x${r.height.toFixed()}: ${name(e)}`);
          const x = r.left + r.width / 2, y = r.top + r.height / 2;
          const m = main?.contains(e) ? main.getBoundingClientRect() : { top: 0, bottom: 844 };
          if (y > m.top && y < m.bottom && !document.querySelector('.sheet')) { const top = document.elementFromPoint(x, y); if (top && !e.contains(top)) bad.push(`covered: ${name(e)} by ${name(top)}`); }
        }
      }
      const boxes = []; const w = document.createTreeWalker(document.querySelector('.screen'), 4);
      while (w.nextNode()) { const n = w.currentNode; if (!n.textContent.trim() || n.parentElement.closest('svg') || (document.querySelector('.sheet') && !n.parentElement.closest('.sheet'))) continue; const g = document.createRange(); g.selectNodeContents(n); for (const r of g.getClientRects()) {
          boxes.push([r, n.textContent.trim().slice(0, 20)]);
          const c = n.parentElement.closest('button,.tag,.sample,.block,.quiet,.key,.arch,.screen')?.getBoundingClientRect();
          if (r.left < c.left - 1 || r.right > c.right + 1 || r.top < c.top - 6 || r.bottom > c.bottom + 6) bad.push(`text leaves its box: "${n.textContent.trim().slice(0, 30)}"`);
        } }
      for (let i = 0; i < boxes.length; i++) for (let k = i + 1; k < boxes.length; k++) { const [a, s] = boxes[i], [b, t] = boxes[k]; if (Math.min(a.right, b.right) - Math.max(a.left, b.left) > 2 && Math.min(a.bottom, b.bottom) - Math.max(a.top, b.top) > 8) bad.push(`overlap: "${s}" and "${t}"`); }
      return bad;
    });
    errors.push(...found.map((f) => `${j.id} ${j.theme}: ${f}`));
    if (j.theme === 'light' || dark.includes(j.id)) await p.screenshot({ path: `${out}/${j.n}-${j.id}${j.theme === 'dark' ? '-dark' : ''}.png` });
  }
};
await Promise.all([work(), work(), work(), work()]);
// The same screens inside a phone browser: every button must be reachable, nothing may stick out sideways.
await Promise.all([[390, 664], [360, 560], [320, 568]].map(async ([width, height]) => {
  const p = await (await browser.newContext({ viewport: { width, height }, isMobile: true, hasTouch: true })).newPage();
  await p.goto(page0);
  await p.evaluate(() => document.fonts.ready);
  for (const id of ids) {
    await p.evaluate((i) => { history.replaceState(null, '', `#${i}`); draw(); }, id);
    const found = await p.evaluate(() => {
      const bad = [], doc = document.documentElement;
      if (doc.scrollWidth > innerWidth + 1 || doc.scrollHeight > innerHeight + 1) bad.push(`page is ${doc.scrollWidth}x${doc.scrollHeight}`);
      for (const b of document.querySelectorAll(document.querySelector('.sheet') ? '.sheet button' : '.screen button')) {
        b.scrollIntoView({ block: 'center' });
        const r = b.getBoundingClientRect(), top = document.elementFromPoint(r.left + r.width / 2, r.top + r.height / 2);
        if (!top || !b.contains(top)) bad.push(`cannot be tapped: ${(b.getAttribute('aria-label') || b.textContent).trim().slice(0, 30)}`);
      }
      return bad;
    });
    errors.push(...found.map((f) => `${id} on a ${width}x${height} phone: ${f}`));
    if (process.env.PHONE_PICTURES && width !== 360) { await p.evaluate(() => document.querySelector('.main')?.scrollTo(0, 0)); await p.screenshot({ path: `${process.env.PHONE_PICTURES}/${width}-${id}.png` }); }
  }
}));
const lib = await ctx.newPage();
await lib.setViewportSize({ width: 1048, height: 900 });
await lib.goto(new URL('../screens/components.html', import.meta.url).href);
await lib.evaluate(() => document.fonts.ready);
for (const theme of ['light', 'dark']) await lib.locator(`main[data-theme=${theme}]`).screenshot({ path: `${out}/../components-${theme}.png` });
await browser.close();
errors.sort().forEach((e) => console.log(e));
const serious = errors.filter((e) => !/: scrolls \d+px$/.test(e)).length + reach.length;
console.log(`${ids.length} screens, ${dark.length} dark versions, ${serious} problems`);
process.exitCode = serious ? 1 : 0;
