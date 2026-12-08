# EnergIA

**English** · [Français](README.fr.md)

What your AI usage amounts to, in energy, CO₂, water and euros.

EnergIA estimates the footprint of your conversations with ChatGPT, Claude, Gemini, Mistral, Copilot,
Claude Code and Claude Cowork. It comes in two forms that share the same page:

- a **web page** where you import your ChatGPT, Claude, Gemini, Mistral or Copilot export, which you can
  [try online](https://darkxander.github.io/EnergIA/) without installing anything;
- a **macOS menu bar item** ([SwiftBar](https://github.com/swiftbar/SwiftBar) plugin) that
  shows today's estimated energy for Claude Code and opens the dashboard on click.

The app is in English and French. It follows your browser's language (French for a French
browser, English otherwise), and the link at the top right of the page switches language.

![EnergIA dashboard with the sample data: filters and exports, energy, CO₂, water and cost tiles, the monthly chart for ChatGPT and Claude, then the table by model](docs/capture-en.jpg)

*The dashboard, here with the built-in sample data.*

![The four summary tiles in dark theme: 191 kWh, 87.6 kg CO₂e, 860 L and €17,295 at API prices](docs/tuiles.png)

*The summary tiles, here for eight months of real Claude Code usage, with the world average
for CO₂.*

All figures are **order-of-magnitude estimates**: providers do not publish the actual
consumption of their models. See [Limitations](#limitations).

## What it shows

- Four tiles: energy, CO₂, water and cost, each with a low and high range and equivalents
  (smartphone charges, kilometres by car, glasses of water).
- A chart by day or by month, by service, with a table view.
- A table by model.
- A period filter (from "Today" to the whole history) and a service filter.
- The choice of the country whose electricity is used to compute CO₂ (27 countries and
  regions).
- The change from the previous period, on the energy and cost tiles, as soon as a period is
  chosen.
- Optional alert thresholds, in energy or in euros, per day or per month: the page shows
  where you stand with a dot (green, orange from three quarters of the threshold, red
  above it). The colours only compare with your own threshold: EnergIA does not say what a
  reasonable consumption is.
- A CSV export of the period and service shown: one row per day, per service and per
  model, with tokens, energy, CO₂, water and cost. In English the file uses commas and a
  decimal point; in French, semicolons and a decimal comma, as a spreadsheet set to French
  expects.
- A summary image to share (PNG, 1200 × 630): the four figures for the period and service
  shown, with their equivalents.
- Calculation assumptions that can all be changed.

## Using the web page

The simplest way is the online version: <https://darkxander.github.io/EnergIA/>. It is the same page, hosted by
GitHub Pages; your files are still analysed in your browser and are not sent anywhere. It
needs a browser from about 2021 or later, and from 2023 or later to open `.zip` archives
directly; on an older one, the page says so instead of staying blank.

The online version counts its visits, to know whether the page is used. Each time the page
is opened, one request goes to [GoatCounter](https://www.goatcounter.com), a free-software
audience counter that sets no cookie. It carries the page's address and the name of the
site you came from, and nothing about your files, your figures or your settings. No
third-party code runs in the page. Nothing is counted if your browser asks not to be
tracked (Do Not Track, Global Privacy Control), nor on a copy you run yourself, nor in the
menu bar plugin. The code is in [`src/visits.js`](src/visits.js).

To run it yourself, the page loads JavaScript modules, so it needs a local server:

```sh
python3 -m http.server 8791 --bind 127.0.0.1
```

Then open <http://localhost:8791> and import your export (`.zip`, `.json` or `.csv`):
drop it anywhere on the page, or click "Choose a file". "See an example" shows made-up
data.

To get an export:

- **ChatGPT**: Settings → Data controls → Export data.
- **Claude**: Settings → Privacy → Export data, on the web or in the desktop app (not on
  mobile). The link sent by email expires after 24 hours.
- **Gemini**: on [takeout.google.com](https://takeout.google.com), tick only "My Activity",
  then in its options keep only Gemini Apps and choose the JSON format. By default Google
  provides HTML, which is not read.
- **Mistral** (Le Chat, now Vibe): on
  [admin.mistral.ai/account/export](https://admin.mistral.ai/account/export), "Export"
  button ([Mistral's help](https://help.mistral.ai/en/articles/347623-how-do-i-export-my-data-from-vibe)). You get a `.zip` archive.
- **Copilot**: on [account.microsoft.com/privacy](https://account.microsoft.com/privacy),
  under Copilot, "Export all activity history". You get `.csv` files.

Files are analysed in the browser. None of their content is sent over the Internet, and the text of your
conversations is not kept: only counters per day and per model are stored in the browser's
local storage, grouped by conversation under an anonymous key.

A new import adds to the previous one for the same service. A conversation already imported
is not counted twice: it is updated if it has grown. So you can import a more recent export
of the same account, or the exports of several accounts. "Remove" starts again from
scratch.

## Adding up a team's usage

Nothing is centralised, and there is no account and no server:

1. Each member opens the "Team" section of their page, enters a name or a pseudonym, and
   clicks "Export my team file". The file (`.json`) contains that name and their counters
   per day, per service and per model: no text, no conversation title.
2. Each sends their file to the person who does the total, by whatever means they choose.
3. That person imports the files received like any export. A "Team" view appears: the same
   tiles, chart and tables, for the whole team, plus a table per member. The CSV export and
   the summary image follow the view shown.

A more recent file from the same member replaces the previous one. The calculations use the
assumptions of the person who does the total, not those of each member. Alert thresholds
stay personal and are not shown in the team view.

The "Monthly report" button, next to the exports, produces a report for the chosen month: a
standalone HTML file, to read in a browser or to print as a PDF. It gives the month's four
figures with their range and the change from the previous month, the tables per member, per
service and per model, the change over six months, then the method and the assumptions
used. It follows the view and service shown, so it also exists for your own data alone.

### Organisation usage reports

An administrator can also import the usage reports of the Anthropic and OpenAI APIs: these
are real tokens for the whole organisation, per day and per model, far more reliable than
an estimate from the text. An admin key is needed; it stays with you, the page only reads
the resulting file.

The simplest way is the "Export" button of the console's usage page: the `.csv` file you
get is imported as it is. Take the tokens export (Anthropic) or the activity export
(OpenAI), grouped by model; the cost export holds no token count, which the page
recognises and says. Without a console, the usage APIs give the same thing as JSON:

```sh
curl "https://api.anthropic.com/v1/organizations/usage_report/messages?starting_at=2026-11-01T00:00:00Z&ending_at=2026-12-01T00:00:00Z&bucket_width=1d&group_by[]=model&limit=31" \
  -H "anthropic-version: 2026-10-21" -H "x-api-key: $ANTHROPIC_ADMIN_KEY" > anthropic-usage.json

curl "https://api.openai.com/v1/organization/usage/completions?start_time=1793491200&bucket_width=1d&group_by=model&limit=31" \
  -H "Authorization: Bearer $OPENAI_ADMIN_KEY" > openai-usage.json
```

Then import the `.json` files like any export: two services appear, "Anthropic API" and
"OpenAI API". Ask for reports per day and grouped by model: without that grouping, the
model is unknown and an indicative price is applied. A day imported a second time replaces
the previous one.

Good to know:

- Parsing follows the official references of both APIs
  ([Anthropic](https://platform.claude.com/docs/en/manage-claude/usage-cost-api),
  [OpenAI](https://developers.openai.com/api/reference/resources/organization/subresources/usage)),
  but **has not been checked on real answers**, and the commands above have not been
  tried, for lack of an admin key. `start_time` is a date in Unix seconds (here 1 November
  2026).
- If an answer says `has_more`, the following pages have to be requested; a file may hold
  one answer or a list of answers.
- Anthropic's report does not count requests: the column stays at 0.
- **The consoles' `.csv` files are read without having been checked on real files.**
  Neither provider documents their columns. Anthropic's come from a real file published by
  a user and from programs that read these exports. For OpenAI, the old format (before
  2026) comes from a real file; of the current one, only column names are known, not a
  whole header. Columns are found by name, not by position.
- Beware of double counting: Claude Code usage paid with an API key appears both in the
  report and in the measurements made on the computer.

## One-command install (macOS, Linux)

```sh
curl -fsSL https://raw.githubusercontent.com/darkxander/EnergIA/main/install.sh | sh
```

The script ([install.sh](install.sh)) does not ask for administrator rights. It needs
Python 3.9 or later. It:

- copies EnergIA into `~/.local/share/EnergIA`; run again, it updates that copy;
- creates the `energia` command in `~/.local/bin`, which opens the dashboard in your
  browser (the [server-only mode](#server-only-mode-windows-linux-macos));
- on macOS, links the plugin to SwiftBar. If SwiftBar is missing and Homebrew is present,
  it installs it with Homebrew; otherwise it tells you what to do. An EnergIA plugin
  already linked elsewhere is left as it is.

If you prefer to read a script before running it, download it first, then run
`sh install.sh`. To uninstall: `sh install.sh --uninstall` (counters and settings are
kept).

Checked on macOS and on Linux (Debian, in a container).

### On Windows

In PowerShell:

```powershell
irm https://raw.githubusercontent.com/darkxander/EnergIA/main/install.ps1 | iex
```

The script ([install.ps1](install.ps1)) does not ask for administrator rights and does not
install Python: it needs Python 3.9 or later, already there. It:

- copies EnergIA into `%LOCALAPPDATA%\Programs\EnergIA`; run again, it updates this copy;
- creates an "EnergIA" shortcut in the Start menu, which opens the dashboard in your
  browser and adds the icon to the notification area, with no console window. Used again
  while EnergIA is already running, the shortcut simply shows the dashboard again.

To read the script before running it, download it, then run
`powershell -ExecutionPolicy Bypass -File install.ps1`; add `-Uninstall` to uninstall
(counters and settings are kept).

**This script has not been tried on real Windows yet.** It was run with PowerShell 7 on
Linux, in a container: copying the files, updating, uninstalling and the error cases work.
Creating the shortcut, finding Python on Windows and Windows PowerShell 5.1 could not be
tried. If you run it, feedback in an [issue](https://github.com/darkxander/EnergIA/issues)
really helps.

## Installing in the menu bar by hand (macOS)

Requirements: macOS, Python 3.9 or later, and SwiftBar.

```sh
brew install --cask swiftbar
chmod +x EnergIA.py
ln -s "$PWD/EnergIA.py" ~/.config/swiftbar/EnergIA.py
```

Replace `~/.config/swiftbar` with your SwiftBar plugin folder if it is different. The title
shows, for example, `⚡ 1.02 kWh` (`⚡ 1,02 kWh` in French); a click opens the dashboard. If
you have set an alert threshold in the calculation assumptions (energy or cost, per day or
per month), a dot replaces the lightning bolt: green (`🟢 1.02 kWh`), orange from three quarters of
a threshold (`🟠`), red as soon as one of them is exceeded (`🔴`). For this the plugin only counts what it measures, Claude Code and Cowork; the
page also adds the imported exports.

When the menu bar is crowded, macOS silently hides the items that no longer fit, especially
on a screen with a notch. The "Compact title" checkbox, in the calculation assumptions of
the plugin window, then shortens the title: no bolt, no spaces and fewer digits (`523Wh`, `1.3kWh`). The text
turns orange near the threshold, and red above it. This is often enough to make it fit, with no guarantee. The
plugin uses the language shown in the page, and the language of macOS until the page has
been opened.

![Screenshot of the right-hand side of the menu bar: the EnergIA item with the compact title, “654Wh” without the bolt, among the other icons](docs/barre-de-menus.png)

*The item in the menu bar, here with the compact title and an estimated 654 Wh for the current day.*

The plugin:

- reads Claude Code's local logs (`~/.claude/projects`), where each reply is recorded with
  its model and its real token counts, and re-reads them every minute;
- reads the Claude app's Cowork sessions the same way
  (`~/Library/Application Support/Claude/local-agent-mode-sessions`), shown as a separate
  service;
- keeps only counters per day and per model, in `~/Library/Caches/EnergIA`; these counters
  outlive Claude Code's clean-up of old logs;
- serves the page on `127.0.0.1:18791`, reachable only from your Mac;
- fetches once a day the ECB's euro/dollar reference rate, and the model prices published
  by this project (`darkxander.github.io/EnergIA/src/prices.json`). These are its only two
  Internet connections; they download a public file and send no data.

To import an export from the menu bar window, use the "Choose a file" button: the
plugin opens the macOS file picker and passes the chosen file to the page. Drag and drop is
not possible there, because SwiftBar closes its window as soon as you start dragging a
file. The footer links (donation, source code) open in your default browser. The "Export
as CSV" and "Image to share" buttons save the file in your Downloads folder and show it in
the Finder, because this window cannot download.

To uninstall, delete the `~/.config/swiftbar/EnergIA.py` link, then quit and relaunch
SwiftBar.

## Server-only mode (Windows, Linux, macOS)

Without SwiftBar, the same program can run on its own and open the dashboard in your
browser, with live Claude Code measurements. All it needs is Python 3.9 or later:

```sh
python3 EnergIA.py --serve
```

On Windows, the command is usually `py EnergIA.py --serve`. The dashboard opens at
`http://127.0.0.1:18791/`; stop the program with Ctrl+C. Two options: `--port` to change the
port, `--no-browser` to leave the browser closed.

On Windows, an icon is added in the notification area, next to the clock: a lightning bolt
whose tooltip gives the day's estimated energy. A click opens the dashboard, a right click
offers "Open" and "Quit". The bolt turns red when an alert threshold is exceeded. The
`--no-tray` option runs the program without this icon, and `pyw EnergIA.py --serve` runs it
without a console window. **This icon has not yet been tried on a real Windows machine**:
only its logic is tested, against a fake Windows. If it cannot be created, the program says
so and the dashboard stays open.

In this mode, importing an export and the links work as in the online version. Counters and
settings are kept in the system's usual folders (`%LOCALAPPDATA%` and `%APPDATA%` on
Windows, `~/.cache` and `~/.config` on Linux).

This mode has been checked on macOS and on Linux (Debian, in a container, with Python 3.12
and 3.13). It has not yet been tried on Windows: if you run it there, feedback in an
[issue](https://github.com/darkxander/EnergIA/issues) is welcome. The location of Cowork
sessions on Windows, in particular, is a guess.

## How the estimates are made

1. **Tokens.** For conversation exports, the number of tokens is estimated from the length
   of the text (about 4 characters per token, 3.5 for a Claude export), and the context
   re-read at each reply is counted. For Claude Code, tokens are measured, not estimated.
2. **Energy.** Each model is placed in a category (light, standard, large, reasoning) that
   sets an energy per thousand generated tokens. A token read weighs a fraction of a token
   generated, and a token re-read from the cache a smaller fraction still.
3. **CO₂ and water.** Energy is multiplied by a carbon intensity (g CO₂e/kWh) and by a
   water consumption (4.5 L/kWh by default, counting both the cooling of the data centre
   and the generation of its electricity). The carbon intensity is that of the chosen country, the world
   average by default (458 g CO₂e/kWh in 2025). The values per country
   ([src/carbon.json](src/carbon.json)) are lifecycle emissions, collected on 27 November
   2026: Ember (2026), with processing by [Our World in Data](https://ourworldindata.org/grapher/carbon-intensity-electricity).
4. **Cost.** What these tokens would cost if paid by usage, at the public prices of the
   Anthropic and OpenAI APIs ([src/prices.json](src/prices.json)), converted to euros.

The default values are in [src/defaults.json](src/defaults.json) and can be changed under
"Calculation assumptions".

The detail, assumption by assumption, with the sources and what remains fragile, is in
[Method and sources](METHOD.md).

## Limitations

- **Energy per token is not published.** The default factors are order-of-magnitude
  choices, anchored on the few public figures (about 0.3 Wh for a typical chat request).
- **The weight of tokens re-read from the cache is the most uncertain assumption.** They
  make up most of Claude Code's volume, and their weight (2% of a token read by default)
  changes the total a great deal.
- **The country to choose is where the models run, not necessarily yours.** Providers do
  not say in which data centre a request is handled; the world average is a default
  choice, not a measurement.
- **The cost is not your bill.** With a subscription, you pay the plan, not the tokens.
  Current prices are applied to the whole history.
- **Prices follow a public list, not the official pages.** The prices in
  [src/prices.json](src/prices.json) were first collected by hand from Anthropic's and
  OpenAI's pricing pages. Every week, a GitHub task compares them with the
  [list kept by the LiteLLM project](https://github.com/BerriAI/litellm/blob/main/model_prices_and_context_window.json), corrects what has changed and adds new
  models; an installed plugin picks that file up once a day. The list is kept by a
  community: it can lag or be wrong. A price that would move more than 4-fold at once is
  refused and the update stops. Not followed: the price of web search, and older models
  withdrawn from the API (GPT-3.5 Turbo, GPT-4, GPT-4 Turbo, GPT-4.5, o3-mini, o4-mini,
  deep research), which keep the last price published by OpenAI, collected on
  26 November 2026. Models missing from the list keep an indicative price per category,
  marked with an asterisk.
- **ChatGPT's model names are not the API's.** The ChatGPT export refers to models by
  internal names. When the correspondence is known (for example
  `text-davinci-002-render-sha` for GPT-3.5, or `o3-mini-high` for o3-mini), the real price
  is applied. OpenAI publishes no correspondence for recent names (`gpt-6`,
  `gpt-5-3`, their mini variants, `research`, `auto`): they keep the indicative price.
- **claude.ai and ChatGPT conversations are not read automatically.** They are not stored
  on the Mac in a usable form: you have to import an export, and import a new one to
  update the figures.
- **The Claude export is not always available.** With an organisation account (Team or
  Enterprise), the export button only appears if an owner of the organisation has allowed
  members to export their data. Without that, claude.ai conversations cannot be counted.
- **Exports.** The Claude export does not say which model was used. The hidden reasoning of
  reasoning models does not appear in exports, and images are not counted. Parsing has
  been checked on a real ChatGPT export; for the Claude export, only on test files.
- **Gemini and Copilot: parsing not checked on real exports.** Google and Microsoft do not
  document these formats. Parsing relies on public descriptions, which for Gemini do not
  agree with each other: three shapes are accepted. These exports do not say which model
  answered: the "standard" category and an indicative price are applied. The Gemini export
  may omit replies, and the Copilot export does not identify conversations: they are
  rebuilt from their title. If you import one of these exports, feedback in an
  [issue](https://github.com/darkxander/EnergIA/issues) is welcome.
- **Mistral: reading not checked on a real export.** Mistral does offer an export, but
  does not document its format: it is taken from two open-source programs that read these
  archives (one file per conversation, a list of messages). The export does not say which
  model answered; the "standard" category and an indicative price are applied.

## Code layout

| Path | Role |
|---|---|
| `index.html`, `styles.css`, `src/app.js` | The page and its interface |
| `src/parsers.js`, `src/zip.js` | Reading ChatGPT, Claude, Gemini, Mistral and Copilot exports, and usage reports |
| `src/i18n.js` | Interface texts in French and English |
| `src/csv.js` | Writing the CSV export |
| `src/card.js` | Drawing the summary image |
| `src/visits.js` | Visit counter of the online version |
| `src/report.js` | The monthly report document |
| `src/model.js` | Computing energy, CO₂, water and cost |
| `src/defaults.json`, `src/prices.json`, `src/carbon.json` | Default assumptions, model prices, carbon intensity per country |
| `METHOD.md`, `METHOD.fr.md` | Method and sources |
| `install.sh`, `install.ps1` | One-command install (macOS and Linux; Windows) |
| `EnergIA.py`, `menubar/` | SwiftBar plugin and server-only mode: Claude Code logs, local server, exchange rate, Windows icon |
| `tools/make_icons.py` | Draws the two Windows icons |
| `tools/stamp.mjs` | Stamps the page's files with a version number |
| `tools/prices.mjs`, `.github/workflows/prices.yml` | Updates the model prices, every week on GitHub |
| `test/` | Tests |

No dependencies: JavaScript with no build step, Python with the standard library only.

## Tests

```sh
node --test
python3 test/test_menubar.py
```

After changing `styles.css` or a file in `src/`, run `node tools/stamp.mjs`. It writes into
`index.html` a version number computed from these files, so that browsers never mix a new
page with an old script kept in their cache. The tests fail if the number is out of date.

## Roadmap

These are intentions, with no dates and no commitment. What was planned is written; what
remains is mostly checking it in real conditions and making it known.

1. **Checking what could not be checked.** Several parts were written without being able
   to try them in real conditions. If you are in one of these cases, feedback in an
   [issue](https://github.com/darkxander/EnergIA/issues) really helps:
   - **Windows**: nothing has been tried there. The one-command install, the server-only
     mode, its notification-area icon and the location of Cowork sessions;
   - **real exports** from Gemini, Mistral, Copilot and Claude: only the ChatGPT export
     has been read for real;
   - **real usage reports** from Anthropic and OpenAI: the APIs' answers and the consoles'
     `.csv` files. OpenAI's current activity file is the least certain;
   - **the team version** with real people, and printing the report as a PDF;
   - **price updates**: the weekly task runs, but no price has changed since it was set
     up, so its automatic publication has never been used;
   - the one-command install on a Mac where SwiftBar has never been launched;
   - an old browser.
2. **Making EnergIA known.** The aim is to raise awareness of what AI usage amounts to;
   donations from people who find the app useful fund its development. This means
   presenting the app where AI and the environment are discussed.

Then, in no set order:

- **Method**: it is [documented with its sources](METHOD.md). One default value still has
  no source: the weight of tokens re-read from the cache, which matters most for Claude
  Code.
- **Teams**: today, each person sends their file by hand. A collection that asks nothing
  of anyone would be more useful, but it needs a server, hence another way of guaranteeing
  privacy: only worth doing if teams actually use the app.
- **Other sources**: other coding tools, depending on what their exports allow.

Already done, for the record: the server-only mode, English (page, plugin, README,
comments, commit messages, internal names), the choice of country, alert thresholds, the
CSV and image exports, imports that add up, Gemini, Mistral and Copilot, the one-command
install (macOS, Linux, Windows), the team version, the monthly report, reading usage
reports (APIs and console files) and automatic price updates.

## Supporting the project

EnergIA is free and open. If you find it useful, you can support its development with a
donation on [GitHub Sponsors](https://github.com/sponsors/darkxander).

## Licence

EnergIA is distributed under the GNU General Public License, version 3 (GPL-3.0). See
[LICENSE](LICENSE).

Copyright © 2026 Alexandre MATHIEU
