// Shared pieces. Text inside H() stands where reviewed Harari will go.
// It is the Ethiopic alphabet in order, never a Harari word.
const icon = (n, s = 24) => `<svg width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${ICONS[n]}</svg>`;
const go = (id) => (id ? ` data-go="${id}"` : '');
const ibtn = (n, label, to, cls = '') => `<button class="icon ${cls}" aria-label="${label}"${go(to)}>${icon(n)}</button>`;
const btn = (label, to, cls = '', ic = '') => `<button class="btn ${cls}"${go(to)}>${ic && icon(ic)}${label}</button>`;
const H = (t, style = '') => `<span class="eth" lang="gez"${style && ` style="${style}"`}>${t}</span>`;
const am = (t) => `<span class="eth" lang="am">${t}</span>`;
const SAMPLE = '<span class="sample">Sample letters, not Harari</span>';
const weave = (done, of = 12) => `<span class="weave" role="img" aria-label="${done} of ${of}">${Array.from({ length: of }, (_, i) => `<i class="${i < done ? 'd' : ''}"></i>`).join('')}</span>`;
const bar = (title, back, right = '') => `<div class="bar">${back ? ibtn('arrow-left', 'Back', back, 'l') : ''}<h1 class="title grow">${title}</h1>${right}</div>`;
const listen = (cls = 'fill') => ibtn('volume-2', 'Play audio', '', cls);

// Coiled basket seen from above: progress fills it from the centre outwards.
function basket(done, size, colours = ['var(--ink)', 'var(--text)']) {
  const rings = 6, seg = 24, c = 100, total = rings * seg;
  let out = '';
  for (let r = 0; r < rings; r++) {
    const a = 10 + r * 15, b = a + 13;
    for (let s = 0; s < seg; s++) {
      const on = r * seg + s < done * total;
      const star = (s + r) % 6 < (r % 3) + 1;
      const [p, q] = [s, s + 0.92].map((k) => (k / seg) * Math.PI * 2 - Math.PI / 2);
      const pt = (rad, t) => `${(c + rad * Math.cos(t)).toFixed(1)} ${(c + rad * Math.sin(t)).toFixed(1)}`;
      out += `<path d="M${pt(a, p)}L${pt(b, p + 0.06)}A${b} ${b} 0 0 1 ${pt(b, q + 0.06)}L${pt(a, q)}Z" fill="${on ? colours[star ? 0 : 1] : 'var(--line)'}"/>`;
    }
  }
  return `<svg width="${size}" height="${size}" viewBox="0 0 200 200" role="img" aria-label="Basket ${Math.round(done * 100)}% woven"><circle cx="100" cy="100" r="8" fill="${colours[0]}"/>${out}</svg>`;
}

// Gate mark used for the app icon and splash.
const gate = (s, fg, bg) => `<svg width="${s}" height="${s}" viewBox="0 0 100 100" aria-hidden="true"><path d="M8 92V34h12V22h12v12h10V14h16v20h10V22h12v12h12v58Z" fill="${fg}"/><path d="M32 92V66a18 18 0 0 1 36 0v26Z" fill="${bg}"/></svg>`;

const TABS = [['learn', 'house', 'Learn', 'home'], ['dictionary', 'book-open', 'Dictionary', 'dictionary'], ['practice', 'dumbbell', 'Practice', 'practice'], ['culture', 'landmark', 'Culture', 'culture'], ['me', 'user', 'Me', 'me']];
const tabs = (cur) => `<nav class="tabs" aria-label="Main">${TABS.map(([a, i, l, to]) => `<button${go(to)}${a === cur ? ' aria-current="page"' : ''}>${icon(i)}${l}</button>`).join('')}</nav>`;
const status = '<div class="status"><span>9:41</span><i></i></div>';

const SCREENS = [];
function screen(group, id, title, area, html, { wall = false, tab = false } = {}) {
  SCREENS.push({ group, id, title, html: (theme) => `<div class="screen area-${area}${wall ? ' on-wall' : ''}" data-theme="${theme}" data-screen="${id}">${status}${html}${tab ? tabs(area) : ''}</div>` });
}
