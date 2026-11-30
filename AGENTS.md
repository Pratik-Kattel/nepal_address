# Agent Guidelines

- Never invent, guess, or "fix" Nepal administrative data. Only use files in `data/raw/`.
- Report data inconsistencies in the console; never silently correct them.
- Do not run `git commit` or `git push`. I handle all git operations.
- Keep `nepal_address` pure Dart with zero dependencies.
- Use stable integer IDs, never names, as relationship keys.
- Run `dart analyze` and `dart format` after every change.
