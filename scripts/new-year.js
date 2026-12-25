#!/usr/bin/env node

const fs = require("fs");
const path = require("path");
const site = "https://uitslagen.wtos.nl";

const repoRoot = path.join(__dirname, "..");
const prodDir = path.join(repoRoot, "prod");

async function main() {
  const targetYear = resolveTargetYear();
  const sourceYear = targetYear - 1;

  console.log(`Preparing archive for ${targetYear} (copying from ${sourceYear})`);
  ensureYearFolderExists(sourceYear);
  ensureYearFolderMissing(targetYear);

  await prepareArchive(sourceYear, targetYear);
  updatePackageBuildScript(targetYear);
  updateSidebarLinks(targetYear);

  console.log(
    `Finished setting up prod/${targetYear}. Run ` +
      "`node scripts/export-year-data.js --year " +
      targetYear +
      "` once the Firebase data is ready."
  );
}

function resolveTargetYear() {
  const args = process.argv.slice(2);
  for (const arg of args) {
    if (arg.startsWith("--year=")) {
      return parseYear(arg.split("=")[1]);
    }
    if (/^\d{4}$/.test(arg)) {
      return parseYear(arg);
    }
  }

  const years = getProdYears();
  if (!years.length) {
    throw new Error("No prod year folders found, cannot determine target year");
  }
  return years[years.length - 1] + 1;
}

function parseYear(value) {
  const parsed = Number.parseInt(value, 10);
  if (!Number.isFinite(parsed)) {
    throw new Error(`Invalid year: ${value}`);
  }
  return parsed;
}

function getProdYears() {
  return fs
    .readdirSync(prodDir, { withFileTypes: true })
    .filter((entry) => entry.isDirectory() && /^\d{4}$/.test(entry.name))
    .map((entry) => Number.parseInt(entry.name, 10))
    .sort((a, b) => a - b);
}

function ensureYearFolderExists(year) {
  const yearPath = path.join(prodDir, String(year));
  if (!fs.existsSync(yearPath)) {
    throw new Error(`Folder prod/${year} does not exist`);
  }
}

function ensureYearFolderMissing(year) {
  const yearPath = path.join(prodDir, String(year));
  if (fs.existsSync(yearPath)) {
    throw new Error(`Folder prod/${year} already exists`);
  }
}

const styles = ["static/wrs.css", "static/elm-datepicker.css"];

async function prepareArchive(sourceYear, targetYear) {
  const temp = fs.mkdtempSync(path.join(prodDir, ".archive-"));
  try {
    fs.cpSync(path.join(prodDir, String(sourceYear)), temp, { recursive: true });
    const index = path.join(temp, "index.html");
    const template = fs.readFileSync(index, "utf8");
    const live = await download("/");
    fs.writeFileSync(index, archiveHtml(template, live, targetYear));

    fs.mkdirSync(path.join(temp, "static"), { recursive: true });
    const assets = ["wrs.js", ...styles];
    if (live.includes('src="/static/theme.js"')) assets.push("static/theme.js");
    for (const asset of assets) {
      fs.writeFileSync(path.join(temp, asset), await download("/" + asset));
    }
    fs.renameSync(temp, path.join(prodDir, String(targetYear)));
  } catch (error) {
    fs.rmSync(temp, { recursive: true, force: true });
    throw error;
  }
}

async function download(resource) {
  const url = site + resource;
  const response = await fetch(url, { signal: AbortSignal.timeout(30000) });
  if (!response.ok) {
    throw new Error(`Failed to download ${url} (${response.status})`);
  }
  const body = await response.text();
  if (!body.trim()) {
    throw new Error(`Empty response from ${url}`);
  }
  const type = response.headers.get("content-type") || "";
  if (resource !== "/" && (/text\/html/i.test(type) || /^\s*</.test(body))) {
    throw new Error(`Unexpected HTML from ${url}`);
  }
  return body;
}

function archiveHtml(template, live, year) {
  // Keep the archive's static data loader and only sync styling from production.
  function replace(pattern, value, label) {
    if (!pattern.test(template) || !value) {
      throw new Error(`Missing ${label} in archive or production HTML`);
    }
    template = template.replace(pattern, () => value);
  }

  replace(/<title>WTOS Uitslagen \d{4}<\/title>/,
    `<title>WTOS Uitslagen ${year}</title>`, "year title");
  const theme = live.match(/<html\b[^>]*\bdata-theme=["']([\w-]+)["']/i)?.[1];
  replace(/<html\b[^>]*>/i, theme && `<html data-theme="${theme}">`, "theme");

  template = template.replace(/\s*<script src="static\/theme.js"><\/script>/, "");
  if (live.includes('src="/static/theme.js"')) {
    template = template.replace("<head>", '<head>\n    <script src="static/theme.js"></script>');
  }

  const bulma = /https:\/\/cdnjs\.cloudflare\.com\/ajax\/libs\/bulma\/[^"']+\.css/;
  const icons = /https:\/\/use\.fontawesome\.com\/releases\/[^"']+\.js/;
  replace(bulma, live.match(bulma)?.[0], "Bulma stylesheet");
  if (icons.test(live)) {
    replace(icons, live.match(icons)[0], "Font Awesome script");
  } else {
    template = template.replace(/\s*<script\b[^>]*use\.fontawesome\.com[^>]*><\/script>/, "");
  }

  for (const file of styles) {
    const href = new RegExp(`href=["']/?${file.replace(".", "\\.")}["']`);
    if (!href.test(live)) {
      throw new Error(`Missing ${file} in production HTML`);
    }
    replace(href, `href="${file}"`, file);
  }
  return template;
}

function updatePackageBuildScript(targetYear) {
  const packageJsonPath = path.join(repoRoot, "package.json");
  const pkg = JSON.parse(fs.readFileSync(packageJsonPath, "utf8"));
  const build = pkg?.scripts?.build;
  if (!build) {
    throw new Error("package.json scripts.build not found");
  }

  const copySnippet = `cp -r prod/${targetYear} dist`;
  if (build.includes(copySnippet)) {
    console.log(`• package.json already copies prod/${targetYear}`);
    return;
  }

  pkg.scripts.build = `${build} && ${copySnippet}`;
  fs.writeFileSync(packageJsonPath, JSON.stringify(pkg, null, 2) + "\n");
  console.log(`• Added prod/${targetYear} to package.json build script`);
}

function updateSidebarLinks(targetYear) {
  const viewPath = path.join(repoRoot, "src", "App", "View.elm");
  const contents = fs.readFileSync(viewPath, "utf8");
  if (contents.includes(`Uitslagen ${targetYear}`)) {
    console.log("• Sidebar already references the new year");
    return;
  }

  const yearLinkPattern =
    /\n(\s*, p \[ class "menu-label" \] \[ a \[ href "https:\/\/uitslagen\.wtos\.nl\/\d{4}\/", target "_blank", onClick App\.Msg\.CloseMobileMenu \] \[ text "Uitslagen \d{4}" \] \])\n/;
  const match = contents.match(yearLinkPattern);
  if (!match || typeof match.index !== "number") {
    throw new Error("Unable to locate existing year links in App/View.elm");
  }

  const indentWithComma = match[1].match(/^\s*,/);
  const indent = indentWithComma ? indentWithComma[0] : "        ,";
  const link =
    `\n${indent} p [ class "menu-label" ] [ a [ href "https://uitslagen.wtos.nl/${targetYear}/", target "_blank", onClick App.Msg.CloseMobileMenu ] [ text "Uitslagen ${targetYear}" ] ]\n`;
  const updated = contents.slice(0, match.index) + link + contents.slice(match.index + 1);
  fs.writeFileSync(viewPath, updated);
  console.log("• Inserted sidebar link for the new year");
}

main().catch((error) => {
  console.error(error.message);
  process.exit(1);
});
