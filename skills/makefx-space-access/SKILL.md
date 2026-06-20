---
name: makefx-space-access
description: Inspect authenticated Make Effects Space links and recover from makefx.app/spaces/... or /login redirects. Use when a user drops a Make Effects or makefx.app Space URL, asks what is in a Space, or an agent hits the login page while trying to inspect Space content; prefer the makefx CLI, and mint a web session only when browser or curl inspection is needed.
---

# Make Effects: Space Access

Use this skill when a user shares a Make Effects Space link or when browser
inspection lands on `/login`. Do not stop at "could not inspect." The Space is
private; use authenticated Make Effects tooling.

## Default Path: CLI First

1. Extract the Space id from URLs like `https://makefx.app/spaces/<space_id>`.
2. Check whether CLI auth already works by trying a read-only command:

```bash
makefx spaces --id <space_id> --json
```

If it succeeds, the agent is already authorized. If it says `Not logged in` or
`Token expired`, run `makefx login` and retry the same read. Do not ask the user
to log in again until this probe fails.

3. Inspect the Space through the CLI:

```bash
makefx spaces --id <space_id> --json
makefx assets --space <space_id> --json
```

4. For details, use the IDs returned by the CLI:

```bash
makefx assets show <asset_id> --space <space_id> --json
makefx assets download <variant_id> --space <space_id> -o references/<variant_id>
makefx listen --space <space_id> --json
```

Prefer JSON output whenever available. Summarize the content from CLI data
instead of claiming the web page is inaccessible.

## Browser Or Curl Inspection

Only mint a browser/curl session when the task genuinely needs the rendered web
surface, route behavior, headers, screenshots, or media previews.

From the Make Effects app repo, exchange the stored CLI bearer token for a
short-lived web cookie:

```bash
pnpm auth:session-state --format cookie
pnpm auth:session-state --format storage --out .auth/makefx-storage.json
```

Use the cookie for `curl` or the storage state for Playwright. If the helper is
not available in the current checkout, fall back to CLI inspection and tell the
user the browser-cookie bridge requires the Make Effects app repo.

## Recovery Rules

- If `makefx` is missing, install it with `npm install -g makefx`.
- If CLI auth is missing or expired, read commands report `Not logged in` or
  `Token expired`; run `makefx login` and retry the original read.
- If a link redirects to `/login`, treat that as an auth prompt, not evidence
  that the content cannot be inspected.
- If a command lacks `--json`, use the most specific command available and
  parse the stable IDs and names from the output.
- Do not read Cloudflare D1, Durable Object storage, R2, or private media
  buckets directly for ordinary Space inspection.
