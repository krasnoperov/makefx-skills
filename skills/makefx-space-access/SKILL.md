---
name: makefx-space-access
description: Inspect authenticated Make Effects Space links and recover from makefx.app/spaces/... or /login redirects. Use when a user shares a private Space URL; prefer current read-only makefx CLI commands, and mint a web session only for rendered UI inspection.
---

# Make Effects: Space Access

Use authenticated MakeFX tooling when a private Space URL redirects to `/login`.
Do not treat the redirect as evidence that the Space is unavailable.

Before running a cached command, check `makefx --version` and the
[machine-readable CLI contract](https://makefx.app/.well-known/makefx-cli-contract.json).

## Default Path: CLI First

1. Extract the Space ID from `https://makefx.app/spaces/<space-id>`.
2. Probe the exact Space with a read-only command:

```bash
makefx spaces show <space-id> --json
```

If it reports `Not logged in` or `Token expired`, run `makefx login` and retry
the same read.

3. Inspect its Assets:

```bash
makefx assets list --space <space-id> --json
makefx assets show <asset-ref> --space <space-id> --json
makefx variants show <variant-ref> --space <space-id> --json
```

4. Download exact media only when needed:

```bash
makefx assets download <variant-ref> --space <space-id> -o references/result
```

Prefer compact Asset and Variant references returned by the CLI. Summarize from
the authenticated data instead of claiming the web page is inaccessible.

## Browser Or Curl Inspection

Mint a browser/curl session only when the task needs the rendered surface,
route behavior, headers, screenshots, or media previews. From the Make Effects
app repository:

```bash
pnpm auth:session-state --format cookie
pnpm auth:session-state --format storage --out .auth/makefx-storage.json
```

Use the cookie for `curl` or the storage state for Playwright. If this helper is
not available, continue with CLI inspection and explain that the browser-cookie
bridge belongs to the app repository.

## Recovery Rules

- If `makefx` is missing, install it with `npm install -g makefx`.
- If its version is below the published minimum, run the contract's matching
  `packageManagerUpgradeCommands` entry, then verify with `makefx --version`.
- Retry the original read after `makefx login`; do not substitute a different
  command as an auth probe.
- Prefer `--json` where help advertises it.
- Do not read D1, Durable Object storage, R2, or private media buckets directly
  for ordinary Space inspection.
