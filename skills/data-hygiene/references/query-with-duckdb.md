# Query with DuckDB

_An ad-hoc question about data in files is one DuckDB SQL query, shown with its answer._

## Rules

1. **One query, not a throwaway script.**
   Count, filter, group, join, or summarise CSV, JSON, NDJSON, or Parquet files with `duckdb -c "…"` or a `.sql` file rather than a throwaway Python, Node, or shell script:

   ```sh
   duckdb -c "SELECT status, count(*) FROM 'runs/*.json' GROUP BY status ORDER BY 2 DESC"
   ```

   Read files directly by path or glob: `'data.csv'`, `'logs/*.ndjson'`, `read_json('x.json', format = 'array')`, `'data.parquet'`.
2. **Keep `jq` for one field of one document.**
   Extracting `.version` from one `package.json` is a `jq` job.
   Anything across many records or files, or requiring grouping or joins, is a DuckDB query.
3. **Show the query with its answer.**
   Include the SQL beside its result so the reader can verify what was counted and rerun it.
4. **Promote a repeated query into a command.**
   When the same question recurs, commit the query as a named, tested command in the project (see `shell-hygiene`) instead of pasting it across replies.
5. **Provide DuckDB from the dev shell.**
   In Nix projects, add `duckdb` to the dev shell's packages and run it from there rather than installing it globally with `brew`, `pip`, or `nix profile`.
