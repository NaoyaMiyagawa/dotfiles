# Setting up orchestration for a new repo or app

Complete these items before starting the first child. Each item names one job. Build the smallest version that does that job in that repo's language and tooling.

1. **AGENTS.md.** Document what the app is, the stack, the run commands, the layout, and the hard boundaries (security, write paths, test data).
2. **Rules file for children** (for example `docs/agent-sessions.md`). Include repo-specific child rules only: run commands, the lock, the review file path, and the flake log. Do not copy shared rules from `child-rules.md`.
3. **Suite script.** Run every check in CI order on the committed head, refuse a dirty tree, time each step, and write a result file keyed by the head SHA (for example `.git/<app>-suite/<sha>.json`). Print the `| PR | step | ... |` row children paste into reports.
4. **Merge check script.** Accept a PR and output `MERGE`, `RERUN SUITE`, or `CONFLICT`. Output `MERGE` only when the suite result exists for the current head, the review file exists for that head, and the default branch has not changed the PR's files since the suite ran. Never merge.
5. **Lock script.** Add this only if children share a machine resource (one simulator, a GUI app, or a port). Build a FIFO ticket queue around `lockf`. Plain `lockf` lets one waiter starve.
6. **Running notes issue.** Keep one open issue to collect unfixed review notes.
7. **Memory handover.** Keep one `handover.md` in the project's memory folder. Hold only what a new orchestrator cannot read from GitHub or the repo: the sidebar group, merge commands, user decisions in force, open questions, and running children with their thread ids. Remove an item when it is done. Never add dated entries or copies.

Copy these files from an existing repo that already has them (review-kit has all of them under `scripts/`) and adapt them instead of writing from scratch.
