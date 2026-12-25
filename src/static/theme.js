// Run before stylesheets load so a saved theme applies on the first paint.
(() => {
  const key = "wtos-theme";
  const system = window.matchMedia("(prefers-color-scheme: dark)");
  let choice = "system";

  function apply(value) {
    choice = value === "dark" || value === "light" ? value : "system";
    const preferred = system.matches ? "dark" : "light";
    document.documentElement.dataset.theme = choice === "system" ? preferred : choice;
    const picker = document.querySelector("theme-picker select");
    if (picker) picker.value = choice;
  }

  try {
    apply(localStorage.getItem(key));
  } catch {
    apply("system");
  }

  system.addEventListener("change", () => apply(choice));
  window.addEventListener("storage", event => {
    if (event.key === key || event.key === null) apply(event.newValue);
  });

  customElements.define("theme-picker", class extends HTMLElement {
    connectedCallback() {
      const select = this.querySelector("select");
      select.value = choice;
      select.onchange = () => {
        apply(select.value);
        try {
          localStorage.setItem(key, choice);
        } catch {
          // Keep the selection for this page when browser storage is blocked.
        }
      };
    }
  });
})();
