# Verify

A factory run is not done until the repo's tests (and lint, if present) have been run or you have stated that no runner exists.

Detect, in order: `package.json` scripts (`test` / `lint`), `cargo test`, `pytest`, `go test ./...`.

Paste the command and the outcome. Do not claim tests passed without a tool result from this turn.
