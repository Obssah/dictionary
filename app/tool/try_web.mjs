// Opens the built web app on a phone-sized screen, uses it, closes it and opens it again.
// Run: flutter build web --no-web-resources-cdn, then node app/tool/try_web.mjs [folder for pictures]
import { createRequire } from 'node:module';
import { createServer } from 'node:http';
import { existsSync, mkdirSync, readFileSync, statSync } from 'node:fs';
import { dirname, extname, join, normalize } from 'node:path';
import { fileURLToPath } from 'node:url';
const { chromium } = createRequire(import.meta.url)('playwright');
const root = join(dirname(fileURLToPath(import.meta.url)), '../build/web'), out = process.argv[2];
const types = { '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png' };
const server = createServer((q, r) => {
  const file = join(root, normalize(decodeURIComponent(new URL(q.url, 'http://x').pathname)));
  const real = existsSync(file) && statSync(file).isFile() ? file : join(root, 'index.html');
  r.writeHead(200, { 'content-type': types[extname(real)] ?? 'application/octet-stream' }).end(readFileSync(real));
}).listen(0);
const address = `http://localhost:${server.address().port}/`;
const browser = await chromium.launch({ args: ['--use-fake-device-for-media-stream', '--use-fake-ui-for-media-stream'] });
const context = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 2, locale: 'en-GB' });
context.setDefaultTimeout(20000);
const problems = [];
if (out) mkdirSync(out, { recursive: true });

async function open() {
  const page = await context.newPage();
  page.on('pageerror', (e) => problems.push(String(e)));
  page.on('console', (m) => m.type() === 'error' && problems.push(m.text()));
  page.on('request', (q) => !q.url().startsWith(address) && !q.url().startsWith('blob:') && !q.url().startsWith('data:') && problems.push(`asks the internet: ${q.url()}`));
  await page.goto(address);
  // Flutter draws on a canvas. This switch turns on the names that screen readers use, and the test uses them too.
  await page.locator('flt-semantics-placeholder').dispatchEvent('click');
  return page;
}
let n = 0;
const tap = async (page, name) => { await page.getByRole('button', { name }).first().click(); await page.waitForTimeout(400); };
const picture = async (page, name) => out && page.screenshot({ path: join(out, `${String(++n).padStart(2, '0')}-${name}.png`) });

let page = await open();
await page.getByText('Hear it, read it, speak it').waitFor();
await picture(page, 'welcome');
for (const b of ['Start learning', 'Continue', 'To speak with my family', 'Continue', 'A little', 'Create my plan']) await tap(page, b);
await page.getByRole('button', { name: 'Start lesson' }).waitFor();
await picture(page, 'home');
await tap(page, 'Start lesson');
await picture(page, 'lesson');
await tap(page, 'Continue');
await picture(page, 'question');
await tap(page, 'Close');
await tap(page, 'Leave');
await tap(page, 'Dictionary');
await page.getByRole('textbox').click();
await page.keyboard.type('water');
await page.locator('[aria-label*="water"]').first().waitFor();
await page.waitForTimeout(400);
await picture(page, 'search');

// With real content, the first word has a recording. Stand-in content has none.
await page.goto(`${address}#/word/W0001`);
await page.getByText('Examples').first().waitFor();
const play = page.getByRole('button', { name: 'Play sound' }).first();
if (await play.count()) {
  await page.evaluate(() => {
    const start = HTMLMediaElement.prototype.play;
    HTMLMediaElement.prototype.play = function () { this.addEventListener('ended', () => { window.heard = true; }); return start.call(this); };
  });
  await play.click();
  await page.waitForFunction(() => window.heard);
  console.log('A recording plays to its end.');
}
await picture(page, 'word');

// The browser has a pretend microphone that beeps.
await page.goto(`${address}#/speak/W0001`);
await tap(page, 'Record me');
await page.waitForTimeout(1500);
await picture(page, 'recording');
await tap(page, 'Stop recording');
await page.evaluate(() => {
  const start = HTMLMediaElement.prototype.play;
  HTMLMediaElement.prototype.play = function () { this.addEventListener('ended', () => { window.heardMyself = true; }); return start.call(this); };
});
await tap(page, 'Play my recording');
await page.waitForFunction(() => window.heardMyself);
console.log('A recording of the learner plays to its end.');
await picture(page, 'speak');
for (const place of ['share/W0001', 'report/W0001', 'culture', 'house', 'icon', 'widget']) {
  await page.goto(`${address}#/${place}`);
  await page.waitForTimeout(700);
  if (place === 'house') await tap(page, 'basket');
  await picture(page, place.split('/')[0]);
}
await page.close();

page = await open();
await page.getByRole('button', { name: 'Start lesson' }).waitFor();
await picture(page, 'opened-again');

// Save the progress as a file, delete it, and open the file again.
await page.goto(`${address}#/word/W0001`);
await tap(page, 'Save word');
await page.goto(`${address}#/settings`);
const saving = page.waitForEvent('download');
await tap(page, 'Save a copy of my progress');
const saved = await (await saving).path(), copy = JSON.parse(readFileSync(saved, 'utf8'));
if (copy.format !== 1 || copy.saved[0] !== 'W0001') problems.push(`the copy of the progress is wrong: ${JSON.stringify(copy)}`);
await tap(page, 'Delete my progress');
await tap(page, 'Delete');
const picking = page.waitForEvent('filechooser');
await tap(page, 'Open a saved copy');
await (await picking).setFiles(saved);
await page.getByRole('button', { name: 'Use the copy' }).waitFor();
await picture(page, 'use-the-copy');
await tap(page, 'Use the copy');
await page.getByText('Your progress is back.').first().waitFor();
await page.goto(`${address}#/word/W0001`);
await page.getByRole('button', { name: 'Remove from saved' }).first().waitFor();
console.log('The progress goes into a file and comes back from it.');
await browser.close();
server.close();
if (problems.length) { console.error([...new Set(problems)].join('\n')); process.exit(1); }
console.log('The web app works, remembers the learner, and asks nothing of the internet.');
