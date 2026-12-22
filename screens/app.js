const DARK = ['home', 'entry', 'pick', 'map', 'review'];
const query = new URLSearchParams(location.search);
let theme = query.get('theme') || 'light';
const phone = document.getElementById('phone');
const list = document.getElementById('list');
const find = (id) => SCREENS.find((s) => s.id === id) || SCREENS[0];

function draw() {
  const now = find(location.hash.slice(1));
  phone.innerHTML = now.html(theme);
  if (query.has('bare')) return document.body.replaceChildren(phone.firstElementChild);
  document.title = `${now.title} – Harari Dictionary prototype`;
  const groups = [...new Set(SCREENS.map((s) => s.group))];
  list.innerHTML = `<h1>Harari Dictionary</h1><p>Tap the phone to move through the app, or pick a screen.</p><button id="theme">Switch to ${theme === 'light' ? 'dark' : 'light'}</button>` +
    groups.map((g) => `<h2>${g}</h2>` + SCREENS.filter((s) => s.group === g).map((s) => `<a href="#${s.id}"${s === now ? ' aria-current="page"' : ''}>${s.title}</a>`).join('')).join('');
  document.getElementById('theme').onclick = () => { theme = theme === 'light' ? 'dark' : 'light'; draw(); };
}

phone.addEventListener('click', (e) => {
  const b = e.target.closest('button');
  if (!b) return;
  if (b.dataset.go) location.hash = b.dataset.go;
  else if (b.dataset.pick !== undefined) {
    if (b.dataset.pick === 'one') b.parentElement.querySelectorAll('.on').forEach((x) => { x.classList.remove('on'); x.setAttribute('aria-pressed', 'false'); });
    b.setAttribute('aria-pressed', String(b.classList.toggle('on')));
  }
});
const fit = () => phone.style.setProperty('--zoom', innerWidth / 390);
addEventListener('resize', fit);
fit();
addEventListener('hashchange', draw);
draw();
