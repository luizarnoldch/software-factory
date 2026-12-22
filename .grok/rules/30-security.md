# Security

- Do not read or paste secrets from `.env`, `*.pem`, or key files into the transcript.
- Do not add secrets to source, logs, or commits.
- Prefer environment variables and existing secret stores over new files.
- When a change touches auth, user input, or data stores, spawn `[security]` before calling the work done.
