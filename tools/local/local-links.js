// Keep native Flash popups and HTML links on the local runtime.
(function (root) {
  function route(value, origin) {
    origin = origin || 'http://127.0.0.1:18100';
    let url;
    try { url = new URL(String(value || '/'), origin); }
    catch { return origin + '/services/link'; }
    if (url.origin === origin) return url.href;
    if (['127.0.0.1', 'localhost'].includes(url.hostname) && url.port === '18100')
      return origin + url.pathname + url.search + url.hash;
    const host = url.hostname.toLowerCase(), path = url.pathname.toLowerCase();
    const combined = host + path;
    let local = '/services/home';
    if (!['http:', 'https:'].includes(url.protocol)) local = '/services/link';
    else if (/billing|ecash|topup|deposit|charge/.test(combined) || host.startsWith('pay.')) local = '/topup';
    else if (/user\/create|\/register|\/daftar/.test(path)) local = '/register';
    else if (/secure-center|lupapass|password|certification/.test(path)) local = '/services/account';
    else if (/faq|help|guide|getflashplayer|\/cs\//.test(combined)) local = '/services/help';
    else if (/forum|bbs\.|friends/.test(combined)) local = '/services/community';
    else if (/news|notice|activity/.test(path)) local = '/services/news';
    else if (/renren|qq\.com|facebook/.test(host)) local = '/services/social';
    else if (host.startsWith('s1.')) local = '/';
    if (local === '/topup') {
      for (const key of ['username', 'account', 'userName', 'loginName']) {
        const account = url.searchParams.get(key);
        if (account && /^[A-Za-z0-9_]{3,24}$/.test(account)) {
          local += '?username=' + encodeURIComponent(account); break;
        }
      }
    }
    return origin + local;
  }
  if (typeof module !== 'undefined' && module.exports) module.exports = { route };
  if (typeof window === 'undefined') return;
  root.PockieLocalLinks = { route: value => route(value, location.origin) };
  const open = window.open.bind(window);
  window.open = function (url, target, features) {
    return open(route(url, location.origin), target, features);
  };
  document.addEventListener('click', event => {
    const anchor = event.composedPath().find(node => node instanceof HTMLAnchorElement && node.href);
    if (anchor) anchor.href = route(anchor.href, location.origin);
  }, true);
})(globalThis);
