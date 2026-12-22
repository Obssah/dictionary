// Draws the app icon in every size a phone or browser asks for. Run: node app/tool/icons.mjs
import { createRequire } from 'node:module';
import { readdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
const { chromium } = createRequire(import.meta.url)('playwright');
const app = join(dirname(fileURLToPath(import.meta.url)), '..');
const wall = '#00776B', on = '#FFFFFF';
const gate = 'M8 92V34h12V22h12v12h10V14h16v20h10V22h12v12h12v58Z', door = 'M32 92.5V66a18 18 0 0 1 36 0v26.5Z';
const svg = (size, round) => `<svg xmlns="http://www.w3.org/2000/svg" width="${size}" height="${size}" viewBox="0 0 100 100" style="display:block"><rect width="100" height="100" rx="${round}" fill="${wall}"/><g transform="translate(23.5 23.5) scale(.53)"><path d="${gate}" fill="${on}"/><path d="${door}" fill="${wall}"/></g></svg>`;

const files = [];
const res = 'android/app/src/main/res';
for (const [name, size] of [['mdpi', 48], ['hdpi', 72], ['xhdpi', 96], ['xxhdpi', 144], ['xxxhdpi', 192]]) files.push([`${res}/mipmap-${name}/ic_launcher.png`, size, 22]);
const ios = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
for (const f of readdirSync(join(app, ios)).filter((f) => f.endsWith('.png'))) {
  const [, points, scale] = f.match(/-([\d.]+)x[\d.]+@(\d)x/);
  files.push([`${ios}/${f}`, points * scale, 0]);
}
for (const size of [192, 512]) files.push([`web/icons/Icon-${size}.png`, size, 22], [`web/icons/Icon-maskable-${size}.png`, size, 0]);
files.push(['web/favicon.png', 32, 22]);

const browser = await chromium.launch(), page = await browser.newPage();
for (const [file, size, round] of files) {
  await page.setViewportSize({ width: Math.ceil(size), height: Math.ceil(size) });
  await page.setContent(`<body style="margin:0;background:${round ? 'transparent' : wall}">${svg(size, round)}`);
  // The App Store refuses an icon with see-through parts, so square ones are drawn on a full background.
  writeFileSync(join(app, file), await page.screenshot({ omitBackground: round > 0 }));
}
await browser.close();

// Android draws its own shape around this one, and the launch screen uses it too.
const vector = (size, scale) => `<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="${size}dp" android:height="${size}dp" android:viewportWidth="108" android:viewportHeight="108">
    <group android:scaleX="${scale}" android:scaleY="${scale}" android:translateX="${54 - 50 * scale}" android:translateY="${54 - 53 * scale}">
        <path android:pathData="${gate}" android:fillColor="${on}"/>
        <path android:pathData="${door}" android:fillColor="${wall}"/>
    </group>
</vector>
`;
writeFileSync(join(app, res, 'drawable/gate.xml'), vector(108, 0.46));
console.log(files.length + 1, 'icons');
