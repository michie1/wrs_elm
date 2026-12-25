# Installation

Prerequisites:
 * Node LTS
 * Yarn LTS

Get code:

```sh
git clone https://github.com/michie1/wrs_elm &&
cd wrs_elm
```

Install dependencies:

```sh
npm install --legacy-peer-deps
npm install -g elm
npm run make
```

Run dev mode:

```sh
npm run dev
```

Test:

```sh
npm run test
```

Check [http://localhost:8080](http://localhost:8080)

## Update for new year

1. Run `node scripts/new-year.js [--year <year>]`.
   The year is the season that just ended. The script keeps the previous archive’s static data loader and downloads the deployed `wrs.js`, `wrs.css` and `elm-datepicker.css`. Each year uses its own CSS and the live page’s theme and CDN links for Bulma and Font Awesome. If a download fails, rerun the command. Once the files are ready, the script adds the year to the build and sidebar.
2. Export the Firebase data into the new prod folder. This always reads production settings from `prod/config.js`; local `config.js` stays unchanged:
   ```
   node scripts/export-year-data.js [--year <year>]
   ```
3. `npm run build`.
4. Commit & push.
5. Open the published year from the sidebar. Compare its standings and layout with the live site. Check that both local stylesheets load from the year’s own `static/` folder.
6. Export [firebase](https://console.firebase.google.com/u/0/project/cycling-results/database/cycling-results/data) database as a backup. Clear Firebase only after checking the archive and backup.
7. Add a test rider, race & result. Verify if it works. Clear those test rows when real data is created.
