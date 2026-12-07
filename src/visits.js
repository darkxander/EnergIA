// Counts the visits of the online version, and of that version only.
//
// One image request per page load goes to GoatCounter (https://www.goatcounter.com), a
// free-software audience counter that sets no cookie. It carries the page's path and the
// name of the site the visitor came from: nothing about the imported files, the figures
// or the settings. No third-party code runs in the page: the request is built here.
//
// Nothing is counted:
//   - anywhere but on HOST (a local copy, the menu bar plugin, a fork published elsewhere);
//   - if COUNTER is emptied;
//   - for a browser that asks not to be tracked (Do Not Track, Global Privacy Control);
//   - for an automated browser;
//   - on a browser where the page was once opened with "#nocount" at the end of its
//     address (for the author's own visits); "#count" undoes it.

export const HOST = "darkxander.github.io";
export const COUNTER = "energia"; // the GoatCounter site code; empty: nothing is counted
export const OPT_OUT_KEY = "EnergIA.nocount";

// The address to request, or null when this visit must not be counted.
// `page` is { hostname, pathname }, `browser` is { doNotTrack, globalPrivacyControl, webdriver }.
export function visitUrl({ page, referrer = "", browser = {}, optedOut = false, counter = COUNTER, host = HOST }) {
  if (!counter || page.hostname !== host || optedOut) return null;
  if (browser.webdriver || browser.doNotTrack === "1" || browser.globalPrivacyControl) return null;
  const query = new URLSearchParams({ p: page.pathname });
  // Only the name of the site the visitor came from, never the full address.
  let from = "";
  try { from = new URL(referrer).hostname; } catch { /* no referrer, or not an address */ }
  if (from && from !== host) query.set("r", from);
  return `https://${counter}.goatcounter.com/count?${query}`;
}

// Counts this visit if it must be. Returns true when a request was sent.
export function countVisit(win = window) {
  try {
    const { location, document, navigator, localStorage } = win;
    if (location.hash === "#nocount") localStorage.setItem(OPT_OUT_KEY, "1");
    if (location.hash === "#count") localStorage.removeItem(OPT_OUT_KEY);
    const url = visitUrl({
      page: location,
      referrer: document.referrer,
      browser: navigator,
      optedOut: localStorage.getItem(OPT_OUT_KEY) !== null,
    });
    if (!url) return false;
    new win.Image().src = url;
    return true;
  } catch {
    return false; // counting must never break the page
  }
}
