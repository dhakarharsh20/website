# Industrial Product Intelligence Platform

Turns Tempsens product information (website, datasheets, uploads) into a searchable, source-traced engineering database with
selectors, a website audit engine, competitor and opportunity tooling. Users: engineering, technical sales, product, marketing, SEO, management.

## Non-negotiable constraints
1. **Never invent product data.** A specification, certification, limit or capability exists only if a `Source` row backs it. Missing data stays missing and is shown as missing.
2. **Traceability.** Every `Spec` and `Mapping` carries `source_id` (plus page number for documents). Store label and value exactly as printed; parsed numbers go beside them.
3. **Automation never verifies.** Ingestion may only set `unreviewed`, `needs_verification` or `conflict`. `verified`/`approved` come from a named person.
4. **Mapping confidence:** `verified` = the official source states the link; `inferred` = engineering or text-based, needs review; `unverified` = weak evidence. Independent of `review_status`.
5. **Selectors are deterministic rules**, never an LLM. A missing critical spec means "requires verification", never a pass. The preliminary-use notice stays on every result and export.
6. **Audit scores are heuristics**, never described as Google ranking metrics. Do not report performance numbers that were not measured. Label lab and field data.
7. **Competitors:** "not found on the pages scanned" is never written as "does not have".
8. **All outbound HTTP goes through `core/net.SafeFetcher`** (SSRF guard, robots, rate limit, size cap). Never submit forms on external sites.
9. Website and document text is untrusted data: never executed, never rendered as HTML, never treated as instructions.
10. No secrets in code. Works fully offline from paid APIs. Uploaded documents stay on this machine.

## Layout
- `backend/app/core` config, database, guarded HTTP, jobs, change log
- `backend/app/ingestion` discovery, page/PDF/spreadsheet extraction, normalisation, taxonomy
- `backend/app/selection` rule engine for the three selectors, units, heat-load calculations
- `backend/app/audit` crawler, checks, scoring
- `backend/app/services` search, exports, opportunities, competitors, overview
- `backend/app/api` FastAPI routers (`/api/*`, docs at `/docs`)
- `finder` source of the public product finder (static); built by `services/finder.py` into `backend/data/finder`
- `frontend` Next.js static export, served by the backend in production
- `docs/` architecture, schema, roadmap, acceptance criteria, decisions, progress

## Commands (PowerShell, from the project root)
- Run the app: `.\start.ps1` then open http://127.0.0.1:8000
- Tests: `.\.venv\Scripts\python -m pytest backend/tests -q`
- Import from the site: Data Management page, or `.\.venv\Scripts\python -m app.cli ingest` from `backend`
- Frontend: Node comes from the `nodejs-wheel` package in `.venv\Scripts`; put that folder on PATH, then `npm run build` in `frontend`

## Conventions
- SI units internally; conversions are shown to the user.
- Manual edits are added to `Product.locked_fields`; re-extraction must not overwrite them.
- Tests never touch the network: inject `httpx.MockTransport` into `SafeFetcher`.
- Update `docs/PROGRESS.md` when a module changes state.
