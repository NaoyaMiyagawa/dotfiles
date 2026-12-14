# Setting up orchestration for a new repo or app

Do these before the first child starts. Each item names the job. Build the smallest version that does it, in that repo's language and tooling.

1. **AGENTS.md.** What the app is, the stack, the run commands, the layout, and the hard boundaries (security, write paths, test data).
2. **Rules file for children** (for example `docs/agent-sessions.md`). Repo-specific child rules only: run commands, the lock, the review file path, the flake log. The shared rules live in `child-rules.md`; do not copy them in.
3. **Suite script.** Runs every check in CI order on the committed head, refuses a dirty tree, times each step, and writes a result file keyed by the head SHA (for example `.git/<app>-suite/<sha>.json`). It prints the `| PR | step | ... |` row children paste into reports.
4. **Merge check script.** Given a PR, it says MERGE, RERUN SUITE or CONFLICT. MERGE only when the suite result exists for the current head, the review file exists for that head, and the default branch has not changed the PR's files since the suite ran. It never merges.
5. **Lock script**, only if children share a machine resource (one simulator, a GUI app, a port). A FIFO ticket queue around `lockf`. A plain `lockf` lets one waiter starve.
6. **Running notes issue.** One open issue where unfixed review notes collect.
7. **Memory handover.** One `handover.md` in the project's memory folder: orchestrator thread, merge flow, active items. Overwrite it; never add dated copies.

Copy from an existing repo that already has these (review-kit has all of them under `scripts/`) and adapt, rather than writing from scratch.
