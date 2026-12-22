# Verify

A change to Go code is not done until the format, check, unit and integration test commands of `knowledge/README.md` have been run, or you have stated which one could not run and why. Without a `go.mod` or any package there is nothing to run: say so.

The `Stop` hook runs the format and check commands on its own when Go files changed. It does not run the tests: that is on you.

Paste the command and the outcome. Do not claim tests passed without a tool result from this turn.
