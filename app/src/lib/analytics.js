// Traffic analytics through Google Analytics 4 (gtag.js).
//
// The measurement ID comes from the build environment (VITE_GA_ID, set in
// .github/workflows/deploy-app.yml), so local `npm run dev` sessions and
// builds without it load nothing and send nothing.
//
// Besides GA4's automatic page views, the app sends these events. Their
// parameters appear in reports once registered as custom dimensions in GA4
// (Admin > Custom definitions):
//   tab_view           tab (story, explore, methodology), incl. the first
//   country_select     country (ISO3 code, or World Bank code of a region)
//   pace_select        pace (typical, rapid, among the fastest)
//   data_download      file_name

const GA_ID = import.meta.env.VITE_GA_ID;
const enabled = Boolean(GA_ID);

/** Load gtag.js once and configure the GA4 property (standard snippet). */
export function initAnalytics() {
  if (!enabled) return;
  window.dataLayer = window.dataLayer || [];
  // gtag must push the `arguments` object itself, as in Google's snippet.
  window.gtag = function gtag() {
    window.dataLayer.push(arguments);
  };
  window.gtag('js', new Date());
  window.gtag('config', GA_ID);
  const script = document.createElement('script');
  script.async = true;
  script.src = `https://www.googletagmanager.com/gtag/js?id=${GA_ID}`;
  document.head.appendChild(script);
}

/**
 * Send one event to GA4.
 * @param {string} event Event name.
 * @param {Record<string, string>} params Event parameters.
 */
export function track(event, params = {}) {
  if (!enabled) return;
  window.gtag('event', event, params);
}
