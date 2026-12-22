# Child session rules

An orchestrator thread started this child session. These rules apply in every repo. Your brief names the repo's own rules file, which adds repo-specific rules. When the two files conflict, follow the repo file.

## Work

- Create the branch named in your brief from your worktree's starting commit. Keep one issue, one branch, and one PR.
- Copy the playbook steps from your brief into your todo list before starting. Follow them step by step.
- Use only made-up test data or fixtures recorded from this repository. Never record fixtures from another repository.
- Never put text, screenshots, or feedback from the user's work repositories into any fixture, issue, PR body, or review file.
- Never read or write the app's real user-data folder in tests.
- If a visible change goes beyond your brief or an approved mockup, render it, end your turn with `WAITING FOR OWNER` and the image path, and open no PR until the user picks.
- If you hit a flake you did not cause, log it per the repo rules and continue. Do not fix it on your branch.

## Before you report ready

1. Review your diff per `~/dotfiles/.ai/docs/CODE-REVIEW.md`, and write the review file named in the repo rules.
2. **Fresh verify.** Start one subagent that did not write the code. Give it the issue, the PR diff, and the repo's run commands. Ask it to prove the change on the real artifact (launch the app, run the CLI, or hit the endpoint) and try to break it. Fix any failure it proves. Record its verdict in the review file. Skip this step only for docs-only or test-only diffs.
3. Run the repo's full suite once on the exact head commit you report.

## Report

Send every report (READY TO MERGE, WAITING FOR OWNER, blocked) to the orchestrator thread named in your brief with `t3_thread_send` (`mode: "auto"`), and also end your turn with the same text. Never merge, even if the user approves in your thread.

For work you start yourself (the fresh verify, reviews, exploration), use your native sub-agents. Never start T3 threads or `delegate_task` children: those are for the orchestrator's tickets.

End your report with:

- `READY TO MERGE`, followed by the PR as a clickable markdown link with its title
- the head SHA
- the review file path and the fresh verifier's verdict
- `| PR | check | unit tests | build | e2e |` with the wall-clock time of each step (replace column names with the repo's step names)
- unfixed notes, one line each
- `Lessons`: each non-obvious fact that would have saved you time (a gotcha, an unwritten rule, a decision and its reason), one line each with its evidence, or `none`

Format every PR, issue, and commit reference as a clickable markdown link. Re-read this file if your context was compacted since you last read it.
