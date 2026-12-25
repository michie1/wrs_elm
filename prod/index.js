import { start } from "/static/firebase.js";

const useTest = new URLSearchParams(location.search).has("test");
start(Elm, useTest ? testConfig : config);
