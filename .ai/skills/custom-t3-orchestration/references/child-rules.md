# Child session rules

You are a child session started by an orchestrator thread. These rules hold in every repo. The repo's own rules file (named in your brief) adds to them; where the two differ, the repo file wins.

## Work

- Create the branch your brief names from the commit your worktree starts on. One issue, one branch, one PR.
- Follow the playbook in your brief step by step. Copy its steps into your todo list first.
- Fixtures and test data are made up or recorded from this repository only. Never record from another repository.
- Text, screenshots or feedback from the user's work repositories never goes into a fixture, issue, PR body or review file.
- Never read or write the app's real user-data folder in tests.
- A visible change beyond what the brief or an approved mockup shows: render it, end your turn with `WAITING FOR OWNER` and the image path, and open no PR until the user picks.
- A flake you did not cause: log it per the repo rules and carry on. Do not fix it on your branch.

## Before you report ready

1. Review your own diff per `~/dotfiles/.ai/docs/CODE-REVIEW.md` and write the review file the repo rules name.
2. **Fresh verify.** Start one subagent that did not write the code. Give it the issue, the PR diff and the repo's run commands, and ask it to prove the change on the real artifact (launch the app, run the CLI, hit the endpoint) and to break it. Fix what it proves. Record its verdict in the review file. Skip only for docs-only or test-only diffs.
3. Run the repo's full suite once, on the exact head you report.

## Report

Your final message is the report. The orchestrator wakes when you finish. Do not call `t3_thread_send`, and never merge, even if the user approves in your thread.

End with:

- `READY TO MERGE`, then the PR as a clickable link with its title
- the head SHA
- the review file path and the fresh verifier's verdict
- `| PR | check | unit tests | build | e2e |` with the wall-clock time of each step (use the repo's step names)
- unfixed notes, one line each

Every PR, issue and commit reference is a clickable markdown link. Re-read this file and the repo rules file before each report.
