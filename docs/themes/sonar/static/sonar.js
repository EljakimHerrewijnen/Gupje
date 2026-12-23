// Apply the saved color scheme before the first paint, even in a local HTML preview.
(() => {
  // Browsers allow a local search index but block fetching other file URLs for snippets.
  if (location.protocol === "file:" && typeof DOCUMENTATION_OPTIONS !== "undefined") {
    DOCUMENTATION_OPTIONS.SHOW_SEARCH_SUMMARY = false;
  }

  const root = document.documentElement;
  const system = window.matchMedia("(prefers-color-scheme: dark)");
  const key = "gupje-color-scheme";
  let choice;
  try { choice = localStorage.getItem(key); } catch { /* Storage is optional. */ }
  root.dataset.scheme = choice || (system.matches ? "dark" : "light");

  document.addEventListener("DOMContentLoaded", () => {
    const button = document.querySelector(".appearance");
    const apply = scheme => {
      root.dataset.scheme = scheme;
      button.setAttribute("aria-pressed", String(scheme === "dark"));
    };
    apply(root.dataset.scheme);
    button.hidden = false;
    button.addEventListener("click", () => {
      choice = root.dataset.scheme === "light" ? "dark" : "light";
      apply(choice);
      try { localStorage.setItem(key, choice); } catch { /* Keep the page setting. */ }
    });
    system.addEventListener("change", () => {
      if (!choice) apply(system.matches ? "dark" : "light");
    });

    const menu = document.querySelector(".menu");
    if (menu) {
      document.addEventListener("click", event => {
        if (!menu.contains(event.target) || event.target.closest("a")) menu.open = false;
      });
      document.addEventListener("keydown", event => {
        if (event.key === "Escape" && menu.open) {
          menu.open = false;
          menu.querySelector("summary").focus();
        }
      });
    }
  });
})();
