# Database

This folder contains the database artifacts that are checked into the repository.

## Purpose

The `database/` folder is the source of truth for the MariaDB objects used by this project. It exists so a new environment can be bootstrapped without guessing which tables, views, functions, or procedures are required.

## Files

### `schema.sql`

Defines the MariaDB objects used by the app, including:
- core tables such as `events`, `matches`, `players`, `log`, and `settings`
- the twelve-column `odds` table used by `node atp.js odds`, keyed by Svenska Spel event id, with nullable, indexed ATP player ids plus contemporaneous Svenska Spel and nullable TA price pairs
- the `flatly` view
- all required functions and procedures

This is a structure-only dump from the live `atp` database. It contains no
application data and can be executed on its own to recreate the complete
database structure.

The dump includes the score helpers, player lookup/search routines,
`PLAYER_ODDS`, the pure Elo model in `WIN_PROBABILITY_TA`, and the weighted
model in `WIN_PROBABILITY_GPT`.

## How It Is Used

- A fresh database structure can be created by applying `schema.sql`; no other SQL files are required for bootstrap.
- The application expects the required tables, view, helper functions, and any required procedures to already exist.
- The `odds` table definition was copied from live `SHOW CREATE TABLE odds` and restore-tested as a session-local temporary table. The collector never creates or alters database structure.
- The import pipeline updates data in these objects, but it does not create the schema for you.

## Notes

- The project uses MariaDB, even though environment variables use the `MYSQL_` prefix.
- `schema.sql` is the complete, standalone repo-managed structure bootstrap.
- When database logic changes, regenerate and restore-test `schema.sql` so the repo stays in sync with the live database.
- This folder is for schema-level files, not runtime data dumps.

`bets` ingår nu som oförändrad live-struktur för pappersportföljen. `bets.sql` är en separat strukturreferens; inga raddata versioneras. MATCH_LOOKUP finns också i bootstrap-schemat. Kör aldrig hela bootstrap-dumpen mot befintlig produktion vid verifiering.

`avatar` stores player PNGs as MEDIUMBLOB, with a logical players.id key,
a silhouette flag and UTC update timestamp. Migration 021 creates the historical headshots table; migration 022 renames it
and its metadata columns without changing image data.
Use scripts/import-headshots.js to import images transactionally.
