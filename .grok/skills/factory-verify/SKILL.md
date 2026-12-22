---
name: factory-verify
description: >
  Detect and run this repo's tests and lint. Use when the user wants /verify,
  "run the tests", or to confirm a factory change before calling it done.
when-to-use: /verify, run the tests, lint this, did tests pass
argument-hint: "[optional focus]"
---

# Factory verify

1. Detect the runner, in order:
   - `package.json` → package manager from lockfile (`pnpm-lock.yaml`, `yarn.lock`, `bun.lockb`, else npm); run `test` and `lint` scripts if present
   - `Cargo.toml` → `cargo test` (and `cargo clippy` if clippy is available)
   - `pyproject.toml` / `pytest.ini` / `tox.ini` → `pytest`
   - `go.mod` → `go test ./...`
   - `$ARGUMENTS` may name a narrower target; honor it
2. Run the command. Paste command + outcome.
3. If it fails, diagnose from the output. Fix only if the user asked to fix; otherwise report.
4. If no runner exists, say so and stop. Do not invent a test harness.

A verify step is not complete if you skipped the run.
