# Figures from queries

_A stated number is the output of a command run on the data, named in the reply, with the time the data is from._

## Rules

1. **Run a command for each figure.**
   Compute counts, sums, rates, and percentages with a command on the data (`wc -l`, `jq`, `duckdb`, `grep -c`, or SQL) at report time rather than from memory, a skim of output, or counting lines by eye.
2. **Name or show the command.**
   Place the command beside or directly under the figure so the reader can rerun it: `9 succeeded (jq '[.[] | select(.status == "ok")] | length' summary.json)`.
3. **State when the data is from.**
   Include the file modification time, query time, or the run it covers: `wave 3's summary file, 14:05`.
4. **Count the field that means what you claim.**
   Target the field or line recording the reported outcome rather than a proxy that occurs once per item.
   A run that _finished_ is not a run that _succeeded_: 43 `"run ok"` log lines can mean 43 exits while the summary file records 9 ok and 34 nothing-to-do.
   When two sources disagree, report the source that records the outcome and note that they differ.
5. **Recount after the data changes.**
   After a rerun, retry, fix, or added rows, run a fresh command instead of adjusting an earlier figure by hand.
6. **Reserve "about" for explicit estimates.**
   Use "about" or "roughly" only for an estimate, and state its basis (`about 2,000 rows, estimated from file size and a 100-line sample`).
   State counted figures exactly.

## Before stating a figure

- Which command produced it, and is that command in the reply?
- Does the counted field mean what the sentence claims?
- Has the underlying data changed since the command ran?
