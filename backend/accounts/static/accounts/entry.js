// Switch between sign-in and sign-up without a reload; links still work without JS.
(() => {
  const portal = document.querySelector(".portal");
  if (!portal) return;
  const tabs = portal.querySelectorAll("[data-tab]");
  const show = (mode, focus) => {
    portal.dataset.mode = mode;
    tabs.forEach((tab) => tab.setAttribute("aria-selected", String(tab.dataset.tab === mode)));
    if (focus) portal.querySelector(`[data-panel="${mode}"] input:not([type=hidden])`)?.focus();
  };
  tabs.forEach((tab) => tab.addEventListener("click", (event) => {
    event.preventDefault();
    show(tab.dataset.tab, true);
    try { history.replaceState(null, "", tab.getAttribute("href")); } catch (_) {}
  }));
})();
