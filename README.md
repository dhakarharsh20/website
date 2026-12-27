# Industrial Product Intelligence Platform

A local web application that turns Tempsens product information (website, datasheets, uploads) into a searchable engineering database. Every value links to the page or document it came from.

## Start
```powershell
.\start.ps1
```
Then open http://127.0.0.1:8000. Needs Python 3.12 or later. The first run on a new PC installs packages and builds the interface, so it needs internet access. If PowerShell blocks the script: `powershell -ExecutionPolicy Bypass -File .\start.ps1`. After changing the interface, run `.\start.ps1 -Rebuild`.

## First steps
1. **Sign in / First-run setup**: create the initial administrator account (or set `IPI_AUTH_ADMIN_USERNAME` and `IPI_AUTH_ADMIN_PASSWORD` in `.env`). Your display name is recorded when you approve or verify something.
2. **Settings**: manage user accounts and roles (`Admin`, `Reviewer`, `Viewer`) and change passwords.
3. **Data management**: import from the official site, or upload spreadsheets. On this PC the import is already done.
4. **Data management > Specification review**: start with *Sources conflict*, then *Needs verification*.
5. **Data management > Mapping review**: approve or reject industry links.

Imports never verify data. Until a named person does, products count as unreviewed.

## Your data
Everything is in `backend/data`: database, documents, uploads and cached pages. To back up, stop the platform and copy that folder, or use *Data management > Export database*. Set a different place or PostgreSQL in `.env` (see `.env.example`).

## Move to another PC
1. Here: `.\.venv\Scripts\python pack.py` makes `Tempsens-Platform.zip` (about 700 MB, with all data; without `.env`).
2. There: install Python 3.12 or later with *Add python.exe to PATH* ticked, extract the zip, double-click `Start Platform.bat`. The first start needs internet.

The two copies are separate: approvals made on one do not appear on the other. The zip holds private data, so share it only inside the company.

## Limits to know
- **Local-first deployment.** Users sign in with session cookies and role-based access (`Admin`, `Reviewer`, `Viewer`). Use HTTPS (`IPI_COOKIE_SECURE=true`) and set `IPI_ALLOWED_HOSTS` before exposing it beyond this PC.
- Selector results are preliminary and need validation by a qualified engineer.
- Audit scores are heuristics, not Google metrics. Speed is shown only when PageSpeed Insights measured it.
- Pages are read as HTML; JavaScript is not run. Scanned PDFs are stored but not searchable, because there is no OCR.
- The assistant quotes matching passages. It does not reason, and a match can be off topic.

## Development
- Tests: `.\.venv\Scripts\python -m pytest backend/tests -q`
- API documentation: http://127.0.0.1:8000/docs
- Docker: `docker compose up --build`
- More: [architecture and decisions](docs/ARCHITECTURE.md), [database schema](docs/SCHEMA.md), [acceptance criteria](docs/ROADMAP.md), [progress](docs/PROGRESS.md)

## Public website
A separate website for visitors: product finder, products, applications, industries and a searchable knowledge base. It is plain files, so any web host can serve it.

The question box (home page and Knowledge base) works out the product, the industry and the property in a question, then answers with official statements, matching products and the published source. It quotes; it does not write. The word lists are in `backend/app/services/answers.py`: add a phrase there when a question is misread, then build again.

- Shown at once: text and documents already published on tempsens.com, linked to the original, and product links that an official page states.
- Shown after approval: specification values, and products in the finder.
- Never shown: uploads, notes, edited but unapproved fields, guessed links, competitors, audits and opportunities.

1. Approve products under Product intelligence.
2. Reports and exports > Public website: set the email for quote requests, then **Build public version**.
3. **Download for IT** gives a zip to unpack on the web host, for example at `finder.tempsens.com`. After new approvals, build and upload again.

To look at it on this PC: `.\start-finder.ps1`, or `.\start-finder.ps1 -Preview` to include products no one has approved yet. Never publish the preview.
