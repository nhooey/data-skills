---
name: data-hygiene
description: Use when stating counts or rates, comparing speed or size, querying CSV/JSON/Parquet files, or comparing product prices/specs.
---

# data-hygiene

_Back stated figures with commands, comparisons with repeated measurements, file queries with DuckDB, and prices with sources and dates._

## Route by task

Load the topic file that matches the task before writing numbers, benchmarks, queries, or price tables:

| Topic                                                                   | When to read                                                                                      |
| ----------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------- |
| [Figures from queries](references/figures-from-queries.md)              | Stating counts, sums, rates, or percentages from logs, summaries, tests, CI, or data files.       |
| [Measure before concluding](references/measure-before-concluding.md)    | Comparing speed, size, or cost across options, timing builds or tests, or projecting trends.      |
| [Query with DuckDB](references/query-with-duckdb.md)                    | Answering ad-hoc questions over CSV, JSON, NDJSON, or Parquet files.                              |
| [Dated, sourced prices](references/dated-sourced-prices.md)             | Writing or updating buyer's guides, catalogues, product comparisons, quotes, or shopping lists.   |

## Core invariants

- **Figures:** run a command on the data at report time, show the command and data timestamp, count the outcome field rather than a proxy, and label estimates explicitly.
- **Comparisons:** discard a warm-up run, interleave repeated runs (at least 5 for multi-second commands), report median and spread, and call overlapping ranges no measurable difference.
- **File queries:** use one DuckDB SQL query (`duckdb -c` or `.sql`) instead of a throwaway script, show the SQL with the answer, and take `duckdb` from the Nix dev shell.
- **Prices and specs:** pair each entry with its product or spec page URL, ISO 4217 currency code, and ISO 8601 date read; mark entries past the refresh window (30 days default) stale and never invent missing cells.

## Your preferences

!`cat "$(dirname "${CLAUDE_SKILL_DIR}")/data-hygiene.preferences.md" "${CLAUDE_PROJECT_DIR}/.agents/skills/data-hygiene.preferences.md" 2>/dev/null || true`

If your agent doesn't run the line above, read these files yourself if they exist: `data-hygiene.preferences.md` next to this skill's folder, then `.agents/skills/data-hygiene.preferences.md` in the project.
A project's file overrides the user's, and the user's overrides this skill's defaults.

## Related skills

When one of these applies and it's in your skill listing, load it without asking.
If it isn't in your listing, tell the user which skill is missing and ask whether to install it from the same collection this skill came from; don't apply it from memory.

- `shell-hygiene`: turning a DuckDB query run twice into a named, tested command in the project.
- `writing-hygiene`: shaping comparisons as tables with every cell filled and none invented.
- `markdown-hygiene`: table layout, escaping, and one-sentence-per-line Markdown formatting.
