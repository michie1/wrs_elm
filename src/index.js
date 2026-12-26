import config from "../config";
import { Elm } from "./Main";

// Local preview of the real loading screen without opening a Firebase session.
if (new URLSearchParams(location.search).get("preview") === "loading") {
  Elm.Main.init({ flags: { wtosLoginUrl: config.wtosLoginUrl, lastRiderKey: null } });
} else {
  // Load the same native browser module as the static production site.
  import(/* webpackIgnore: true */ "/static/firebase.js")
    .then(({ start }) => start(Elm, config))
    .catch(error => {
      console.error(error);
      document.body.textContent = "Could not start the app. Please reload.";
    });
}
