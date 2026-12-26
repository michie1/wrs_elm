import { initializeApp } from "https://www.gstatic.com/firebasejs/13.5.1/firebase-app.js";
import {
  getAuth, onAuthStateChanged, signInAnonymously, signInWithCustomToken, signOut
} from "https://www.gstatic.com/firebasejs/13.5.1/firebase-auth.js";
import {
  getDatabase, onValue, orderByChild, push, query, ref, update
} from "https://www.gstatic.com/firebasejs/13.5.1/firebase-database.js";

export async function start(Elm, config) {
  const url = new URL(location.href);
  const token = url.searchParams.get("token");
  if (token !== null) {
    url.searchParams.delete("token");
    history.replaceState(history.state, "", url);
  }

  const firebase = initializeApp(config);
  const auth = getAuth(firebase);
  const db = getDatabase(firebase);
  const storageKey = "wrs.lastRider." + config.projectId;
  let lastRiderKey = null;
  try {
    lastRiderKey = localStorage.getItem(storageKey);
  } catch {
    // The form still works when browser storage is blocked.
  }

  const app = Elm.Main.init({
    node: document.getElementById("main"),
    flags: { wtosLoginUrl: config.wtosLoginUrl, lastRiderKey }
  });
  const send = (tag, data) => app.ports.infoForElm.send({ tag, data });

  function report(error) {
    console.error("Firebase operation failed", error.code || error.message);
    window.alert("Something went wrong. Please reload and try again.");
  }

  function listen(source, tag, transform = row => row) {
    return onValue(source, snapshot => {
      const rows = Object.entries(snapshot.val() || {}).map(([key, value]) =>
        transform({ key, ...value })
      );
      send(tag, rows);
    }, report);
  }

  // Finish the token exchange before deciding whether a guest session is needed.
  if (token !== null) {
    await signInWithCustomToken(auth, token).catch(report);
  }

  let subscriptions = [];
  let signedIn = false;
  onAuthStateChanged(auth, user => {
    subscriptions.forEach(unsubscribe => unsubscribe());
    subscriptions = [];

    if (user && !user.isAnonymous) {
      send("UserLoaded", { email: user.uid });
      signedIn = true;
    } else if (signedIn) {
      send("UserSignedOut", true);
      signedIn = false;
    }

    if (!user) {
      signInAnonymously(auth).catch(report);
      return;
    }

    subscriptions = [
      listen(query(ref(db, "riders"), orderByChild("id")), "RidersLoaded"),
      listen(ref(db, "races"), "RacesLoaded", race => ({
        ...race,
        date: new Date(race.date.split(" ")[0]).toISOString()
      })),
      listen(ref(db, "results"), "ResultsLoaded")
    ];
  });

  async function handle({ tag, data }) {
    switch (tag) {
      case "RaceAdd": {
        const race = await push(ref(db, "races"), data);
        send("RaceAdded", race.key);
        break;
      }
      case "RiderAdd": {
        const rider = await push(ref(db, "riders"), data);
        send("RiderAdded", rider.key);
        break;
      }
      case "ResultAdd": {
        const result = await push(ref(db, "results"), data);
        try {
          localStorage.setItem(storageKey, data.riderKey);
        } catch {
          // Elm still remembers the rider for this session.
        }
        send("ResultAdded", { ...data, key: result.key });
        break;
      }
      case "ResultEdit":
        await update(ref(db, "results/" + data.key), {
          result: data.result,
          category: data.category
        });
        send("ResultEdited", data.raceKey);
        break;
      case "RiderEdit":
        await update(ref(db, "riders/" + data.key), { licence: data.licence });
        send("RiderEdited", data.key);
        break;
      case "UserSignOut":
        await signOut(auth);
        break;
      default:
        console.error("Unexpected Elm message", tag, data);
    }
  }

  app.ports.infoForOutside.subscribe(msg => handle(msg).catch(report));
}
