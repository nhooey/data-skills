# data-skills

A Nix flake for [Agent Skills](https://www.anthropic.com/engineering/agent-skills) about handling data honestly: figures that come from queries, comparisons that are measured, ad-hoc questions answered in DuckDB, and prices that carry a source and a date.
It also has a dev shell that installs a curated skill-authoring toolkit at project scope.

Skills are built and installed with [`agent-skills-nix`](https://github.com/nhooey/agent-skills-nix).

## The skills

| Skill                                                     | What it does                                                                                                                          |
| --------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------- |
| [`data-hygiene`](skills/data-hygiene/SKILL.md)            | Router skill for honest data handling: query-backed figures, repeated measurements, DuckDB file queries, and dated, sourced prices.   |

### Topics under `data-hygiene`

| Reference                                                                            | What it covers                                                                                                         |
| ------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------------------------------------------- |
| [`figures-from-queries.md`](skills/data-hygiene/references/figures-from-queries.md)  | Every count, sum, rate or percentage comes from a command run on the data, named in the reply with the data's time.    |
| [`measure-before-concluding.md`](skills/data-hygiene/references/measure-before-concluding.md) | Warm-up, repeated runs, median and spread before claiming one option is faster, smaller or cheaper.                    |
| [`query-with-duckdb.md`](skills/data-hygiene/references/query-with-duckdb.md)        | Answer ad-hoc questions about CSV, JSON, NDJSON or Parquet files with one DuckDB query, shown with its answer.         |
| [`dated-sourced-prices.md`](skills/data-hygiene/references/dated-sourced-prices.md)  | Each price, spec or availability carries its source link, ISO currency code and date read; stale entries are marked.   |

Comparison tables are covered by [`writing-hygiene-information-shape`](https://github.com/nhooey/writing-skills), for when and what to compare, and [`markdown-hygiene-syntax`](https://github.com/nhooey/document-skills), for the table's layout.

Package outputs: `agent-skills-nhooey-data-all`, the aggregate of every skill, and `agent-skill-nhooey-data-hygiene` for the skill above.

## Install

```sh
# install this repository's skills at personal scope (~/.claude/skills/)
nix run github:nhooey/data-skills#install -- --scope=personal

# or at project scope (<repo-root>/.claude/skills/)
nix run github:nhooey/data-skills#install -- --scope=project

# preview / remove
nix run github:nhooey/data-skills#preview   -- --scope=personal
nix run github:nhooey/data-skills#uninstall -- --scope=personal
```

`--scope` is required on every invocation; see the [`agent-skills-nix` install-scope docs](https://github.com/nhooey/agent-skills-nix#install-scope) for the resolver semantics.

## Dev shell

`nix develop` installs the skills used to work on this repo, at project scope, into `<repo-root>/.agents/skills/`, with `.claude/skills` a symlink to it.
The set comes from the `skills-devshell/` sub-flake: agent-skills-nixpkgs' [`skill-collections`](https://github.com/nhooey/agent-skills-nixpkgs/blob/master/sources/combinations/families.nix) combination, the one shared by every skill collection, with no additions.
The set is converged on shell entry: missing skills are installed, changed ones updated, and renamed or dropped ones swept.

The shell's commands:

- `check`: run `nix flake check`, which checks formatting through treefmt, builds every skill, checks each `SKILL.md`'s frontmatter `name` and `description`, and runs the bats tests under `tests/`.
- `fmt`: format the tree with treefmt.
- `skills-dev`: this repository's own tool, in [`scripts/skills-dev.sh`](scripts/skills-dev.sh).
  `skills-dev build` builds every skill, or the ones named; `skills-dev lint` checks each `SKILL.md`'s frontmatter; `skills-dev test` runs the bats tests under `tests/`.
  `skills-dev --help` lists its commands and options.
- `update-flake`: update `flake.lock`.
- `update-skills-devshell`: update the `skills-devshell/` sub-flake's lock.
- `reap-skills`: remove every skill the dev shell installed.
