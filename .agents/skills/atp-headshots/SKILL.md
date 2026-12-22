---
name: atp-headshots
description: Add missing official ATP player headshots for the current top N in atp-tennis using its MariaDB rankings and Codex's in-app browser. Use when asked to add, update, refresh, or verify portraits in the avatar database table; skip existing rows unless replacement is explicitly requested.
---

# ATP headshots

Maintain player portraits in MariaDB's `avatar` table. The API reads this table directly; no local image archive is required. Work from the `atp-tennis` repository root. If the user does not specify a count, default to 20.

## Select players

Run:

```bash
node "<skill>/scripts/list-top-players.js" <count>
```

Replace `<skill>` with this shared skill's absolute directory. Run from the
local `atp-tennis` repository root; the script loads that project's dependencies,
MYSQL_* configuration from `.env` or private local DB_* skill settings, independently of the skill's
iCloud location. Install the project dependencies locally if missing.

This read-only script selects players from MariaDB by their stored `rank`, checks the `avatar` table, and returns only players whose ATP ID has no stored image. If `selectedCount` is zero, make no browser requests and report that all requested headshots already exist in MariaDB.

Only when the user explicitly asks to replace or refresh existing images, append `--refresh` to return every selected player. Selection requires `rank IS NOT NULL` and sorts by `rank` ascending, then ATP ID. Do not filter by `points`: players outside the normal import ranking subset may have a stored rank without points.

## Fetch images

Only official ATP images are permitted (Magnus, 2026-12-22). Never substitute photos from universities, federations, news sites, social media or image generation. If ATP has no portrait, retain/import its official silhouette with placeholder=1 and report the limitation.

Use Codex's in-app browser through the available computer-use tooling. Do not launch Chrome with Playwright and do not use `curl`, Node HTTP, or the backend image proxy; ATP's Cloudflare configuration returns challenges or HTTP 403 for those routes.

1. If the selection contains players, open one hidden in-app browser tab at `https://www.atptour.com/en/players/x/<lowercase-id>/overview`.
2. For each selected player, reuse that tab and navigate to the same URL pattern.
3. Wait for the exact image `img[src*="/-/media/alias/player-headshot/<lowercase-id>" i]`.
4. Use the tab's `pageAssets` capability to list observed assets. Select the single image whose URL contains the exact lower-case ATP ID under `/-/media/alias/player-headshot/`.
5. Bundle that asset, then save it with `node scripts/import-headshots.js /absolute/bundled/asset/path --player <UPPERCASE-ID>` from the repository root. This validates PNG format, recognizes ATP's silhouette, and writes the image and UTC timestamp to MariaDB in a transaction. No file transfer or service restart is needed.
6. In explicit refresh mode, append `--refresh` to the import command. Never use refresh implicitly.

Process players in small groups and report compact progress. In the default missing-only mode, recheck the avatar table for the ATP ID immediately before each browser request and skip existing rows. The importer also preserves existing rows by default. Never overwrite or delete another headshot. In explicit refresh mode, a successful asset may replace the corresponding database row. If ATP presents a CAPTCHA or browser verification, do not attempt to bypass or solve it—stop and report the blocker. Record a missing or invalid player image as a failure and continue when safe.

## Verify

Before finishing:

- Confirm every requested ATP ID has a row in avatar; distinguish actual portraits from placeholder=1 silhouettes.
- Confirm every new image is a valid PNG (ATP portraits normally have 300 x 300 pixels; preserve existing higher-resolution portraits) and compare its stored SHA-256 with the downloaded asset.
- Compare SHA-256 hashes and report duplicates; do not remove them automatically.
- Report the downloaded, skipped-existing, missing, and failed counts and show `git status --short`.

Normal portrait requests authorize writing only avatar rows. Do not modify the backend, frontend, database schema, other table data, commit history, or remote repository unless the user asks separately.
