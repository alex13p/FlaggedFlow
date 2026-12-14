// FlaggedFlow service worker: makes the app installable and opens it quickly.
// Network first, so updates show up straight away; the cached copy is only used when offline.
// Only the app's own files (and the sign-in library) are cached. Mail, calendar and sign-in traffic never is.
const CACHE = 'flaggedflow-v2';
const SHELL = ['./', 'index.html', 'manifest.webmanifest', 'icons/icon-192.png', 'icons/icon-512.png'];

self.addEventListener('install', e => {
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(SHELL)).then(() => self.skipWaiting()));
});
self.addEventListener('activate', e => {
  e.waitUntil(caches.keys().then(keys => Promise.all(keys.filter(k => k !== CACHE).map(k => caches.delete(k))))
    .then(() => self.clients.claim()));
});
self.addEventListener('fetch', e => {
  const req = e.request, url = new URL(req.url);
  const cacheable = req.method === 'GET' && (
    (url.origin === location.origin && !url.pathname.endsWith('/config.js')) ||
    url.href.startsWith('https://cdn.jsdelivr.net/npm/@azure/msal-browser@'));
  if (!cacheable) return;
  e.respondWith(fetch(req).then(res => {
    if (res.ok) { const copy = res.clone(); caches.open(CACHE).then(c => c.put(req, copy)); }
    return res;
  }).catch(() => caches.match(req, { ignoreSearch: true }).then(r => r || caches.match('./'))));
});
