# Measure before concluding

_A claim that one option beats another rests on repeated runs of both, measured the same way, with the difference larger than the spread._

## Rules

1. **Warm up, then discard.**
   Run each option once before measuring and drop that run so cold caches, JIT compilation, downloads, and lazy setup do not skew results.
2. **Run each option several times and state the count.**
   Use at least 5 runs for anything taking seconds, and more when spread is wide.
   Interleave options (`A, B, A, B`) rather than running all of `A` then all of `B` so system drift hits both equally.
3. **Report the median and a spread.**
   Give the median alongside the interquartile range or min–max: `Median 4.2 s (min–max 4.0–4.6 s, 7 runs)`.
4. **Measure both the same way.**
   Use the same machine, command line, input, and conditions, and name what was held constant: CPU load, cache state, build parallelism (`MAKEFLAGS`, `-j`), power, and network state.
5. **Compare the difference against the spread.**
   When ranges overlap or the gap between medians is smaller than either spread, report no measurable difference plainly rather than calling one option "slightly faster".
6. **Treat one run as an anecdote.**
   When only a single run is possible, report it as one observation and draw no conclusion from it.
7. **State sample size and horizon on projections.**
   A trend fitted to a few points states the point count and how far past the last point it extrapolates (`from 4 points over 2 weeks, projected 3 months out`), and labels far extrapolations as guesses.

## Tooling

Prefer a tool that handles repetition and statistics, such as `hyperfine` for commands, over a hand-rolled loop.
In projects using Nix, take `hyperfine` from the dev shell.
