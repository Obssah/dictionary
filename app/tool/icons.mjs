// Draws the app icon in every size a phone or browser asks for. Run: node app/tool/icons.mjs
import { createRequire } from 'node:module';
import { mkdirSync, readdirSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
const { chromium } = createRequire(import.meta.url)('playwright');
const app = join(dirname(fileURLToPath(import.meta.url)), '..');
// Name, wall and gate. The same list is in lib/features/me/extras.dart. Teal is the usual one.
const gates = [['teal', '#00776B', '#FFFFFF'], ['pink', '#B3206A', '#FFFFFF'], ['saffron', '#F5B21A', '#1B1A17'], ['clay', '#BF431D', '#FFFFFF'], ['blue', '#3F4DA8', '#FFFFFF'], ['night', '#14171A', '#F5B21A']];
const teal = gates[0], others = gates.slice(1);
const gate = 'M8 92V34h12V22h12v12h10V14h16v20h10V22h12v12h12v58Z', door = 'M32 92.5V66a18 18 0 0 1 36 0v26.5Z';
const svg = (size, round, [, wall, on]) => `<svg xmlns="http://www.w3.org/2000/svg" width="${size}" height="${size}" viewBox="0 0 100 100" style="display:block"><rect width="100" height="100" rx="${round}" fill="${wall}"/><g transform="translate(23.5 23.5) scale(.53)"><path d="${gate}" fill="${on}"/><path d="${door}" fill="${wall}"/></g></svg>`;

const files = [];
const res = 'android/app/src/main/res';
for (const [name, size] of [['mdpi', 48], ['hdpi', 72], ['xhdpi', 96], ['xxhdpi', 144], ['xxxhdpi', 192]]) for (const g of gates) files.push([`${res}/mipmap-${name}/${g === teal ? 'ic_launcher' : `ic_${g[0]}`}.png`, size, 22, g]);
const ios = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
for (const f of readdirSync(join(app, ios)).filter((f) => f.endsWith('.png'))) {
  const [, points, scale] = f.match(/-([\d.]+)x[\d.]+@(\d)x/);
  files.push([`${ios}/${f}`, points * scale, 0, teal]);
}
// From Xcode 14 one large picture is enough. These are the icons a learner can choose.
for (const g of others) {
  const set = `ios/Runner/Assets.xcassets/Gate-${g[0]}.appiconset`;
  mkdirSync(join(app, set), { recursive: true });
  writeFileSync(join(app, set, 'Contents.json'), `${JSON.stringify({ images: [{ filename: 'icon.png', idiom: 'universal', platform: 'ios', size: '1024x1024' }], info: { author: 'xcode', version: 1 } }, null, 2)}\n`);
  files.push([`${set}/icon.png`, 1024, 0, g]);
}
for (const size of [192, 512]) files.push([`web/icons/Icon-${size}.png`, size, 22, teal], [`web/icons/Icon-maskable-${size}.png`, size, 0, teal]);
files.push(['web/favicon.png', 32, 22, teal]);

const browser = await chromium.launch(), page = await browser.newPage();
for (const [file, size, round, gateOf] of files) {
  await page.setViewportSize({ width: Math.ceil(size), height: Math.ceil(size) });
  await page.setContent(`<body style="margin:0;background:${round ? 'transparent' : gateOf[1]}">${svg(size, round, gateOf)}`);
  // The App Store refuses an icon with see-through parts, so square ones are drawn on a full background.
  writeFileSync(join(app, file), await page.screenshot({ omitBackground: round > 0 }));
}
await browser.close();

// Android draws its own shape around these, and the launch screen uses the teal one too.
const vector = (view, body, size = view) => `<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="${size}dp" android:height="${size}dp" android:viewportWidth="${view}" android:viewportHeight="${view}">\n${body}</vector>\n`;
const path = (d, colour) => `<path android:pathData="${d}" android:fillColor="${colour}"/>`;
for (const [name, wall, on] of gates) {
  const scale = 0.46, end = name === 'teal' ? '' : `_${name}`, colour = `@color/wall${end}`;
  writeFileSync(join(app, res, `drawable/gate${end}.xml`), vector(108, `    <group android:scaleX="${scale}" android:scaleY="${scale}" android:translateX="${54 - 50 * scale}" android:translateY="${54 - 53 * scale}">\n        ${path(gate, on)}\n        ${path(door, wall)}\n    </group>\n`));
  writeFileSync(join(app, res, `mipmap-anydpi-v26/${name === 'teal' ? 'ic_launcher' : `ic_${name}`}.xml`), `<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="${colour}"/>
    <foreground android:drawable="@drawable/gate${end}"/>
    <monochrome android:drawable="@drawable/gate"/>
</adaptive-icon>
`);
}
// The small sign of a reminder. Android colours it itself, so the door is a hole.
writeFileSync(join(app, res, 'drawable/note.xml'), vector(100, `    <path android:pathData="${gate}${door}" android:fillColor="#FFFFFFFF" android:fillType="evenOdd"/>\n`, 24));

// The basket on the wide widget. The same weave as in lib/core/drawings.dart.
const at = (radius, turn) => [100 + radius * Math.sin(turn), 100 - radius * Math.cos(turn)].map((n) => n.toFixed(1)).join(',');
const weave = { '@color/widget_basket': '', '@color/widget_wide_text': '' };
for (let ring = 0; ring < 6; ring++) for (let s = 0; s < 24; s++) {
  const radius = 16.5 + ring * 15, from = s / 24 * 2 * Math.PI, star = (s + ring) % 6 < (ring % 3) + 1;
  weave[star ? '@color/widget_basket' : '@color/widget_wide_text'] += `M${at(radius, from)}A${radius},${radius} 0 0 1 ${at(radius, from + .92 / 24 * 2 * Math.PI)}`;
}
writeFileSync(join(app, res, 'drawable/basket.xml'), vector(200, `    <path android:pathData="M92,100a8,8 0 1 0 16,0a8,8 0 1 0 -16,0" android:fillColor="@color/widget_basket"/>\n${Object.entries(weave).map(([c, d]) => `    <path android:pathData="${d}" android:strokeColor="${c}" android:strokeWidth="13"/>\n`).join('')}`, 76));
console.log(files.length + 2 * gates.length + 2, 'icons');
