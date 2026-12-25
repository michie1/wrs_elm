import config from "../config";
import { Elm } from "./Main";

// Load the same native browser module as the static production site.
import(/* webpackIgnore: true */ "/static/firebase.js")
  .then(({ start }) => start(Elm, config))
  .catch(error => {
    console.error(error);
    document.body.textContent = "Could not start the app. Please reload.";
  });
