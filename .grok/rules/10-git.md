# Git

- Conventional commits: `feat:`, `fix:`, `chore:`, `docs:`, `test:`, `refactor:`.
- Never `git push --force` without `--force-with-lease`.
- Never commit `.env`, `*.pem`, credentials, or secrets.
- Do not commit or push unless the user asked (`/ship` is the exception when they invoked it).
- Do not amend a commit you did not create in this session, and never amend a commit that was already pushed.
