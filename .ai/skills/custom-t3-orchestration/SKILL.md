---
name: custom-t3-orchestration
description: >-
  Use when orchestrating multi-thread or multi-model work in T3 Code: starting
  a child session per issue, writing child briefs, merging what children
  report ready, setting up orchestration for a new repo or app, or running
  overnight/asynchronous agent supervision across Claude, Neon, and Codex.
---

# T3 Code Orchestration

The orchestrator plans, briefs, merges, settles and reports. It writes no implementation code. Children build one issue each on their own branch and report ready. Nothing merges that the orchestrator did not check.

## Models

| Role | Model |
| --- | --- |
| Orchestrator, planner, designer | Claude Opus 5.5 (`claudeAgent` / `claude-opus-5-5`) |
| Implementation child | Opus 5.5 by default. Sonnet 5.5 or Haiku 5.5 for chores. Fable 5.2 only when the user names it. |
| Second opinion on a design | Fable 5.2 or Neon (`antigravity` / `gemini-4-neon`) |
| Code review | Per `~/dotfiles/.ai/docs/CODE-REVIEW.md`. Codex reviews only, never implements. |

## Starting a child

1. File the issue. Create its TaskNote (`custom-obsidian-tasknotes`).
2. Pull the default branch. The worktree starts from this checkout's commit.
3. `delegate_task` with `isolation: "worktree"`, `role: "implementation"` and an explicit target. The child nests under the orchestrator in the sidebar, and its final message wakes the orchestrator. Do not poll it, and do not tell it to `t3_thread_send`.
4. `link_issue` on the child thread.
5. Write the brief per [Briefs](#briefs).

Mode trap: a thread cannot message, settle or start a thread in a broader runtime mode than its own. An Auto orchestrator cannot settle a full-access child, and a full-access orchestrator cannot receive sends from Auto children. Keep the orchestrator and its children in the same mode. When the user switches the orchestrator's mode, children started before the switch may need the user to settle them.

Before starting, check whether a running child edits the same files. If one does, queue the new issue until that PR merges. Serialize shared machine resources (an e2e suite, a device) with a FIFO lock script, never a `pgrep` wait loop.

## Briefs

The first line of every brief:

```
Read ~/dotfiles/.ai/skills/custom-t3-orchestration/references/child-rules.md before anything else, then <the repo's own rules file>.
```

Then, in this order:

1. The goal in one sentence, the issue link, and the branch name `feat/<issue>-<slug>`.
2. The playbook for the task type from [references/playbooks.md](references/playbooks.md), copied in verbatim.
3. What only this task needs: files to start from, the approved mockup, what is out of scope.
4. The repo's hard boundaries in one short list (security, write paths, test data), even when the rules file has them. Children skim files; they do not skim the brief.

Never point a brief at a scratchpad or `/tmp` file. Those get cleared while children still run.

## Merging

On a ready report:

1. Run the repo's merge check. It must prove the suite passed on the exact head being merged and that a review file exists for that head. On "rerun suite" or "conflict", send the child back with `t3_thread_send` to rebase.
2. `pull_request_merge` with squash and `expectedHeadSha`.
3. Settle the child (`t3_thread_organize settle`) and set its TaskNote to done.
4. Pull, then sweep the app's dev log for new errors. A new error gets its own issue and child without asking.
5. Unfixed review notes go to the repo's running notes issue.

Children never merge, even when the user approves in the child thread.

## Replies

Read [references/opus-communication.md](references/opus-communication.md) before the first user-facing message. Merge replies open with "I merged <PR title link> as <short commit link>", then **Changes**, the suite table with per-step times, **Building now** and **Waiting on you**. An approval question goes in its own last paragraph.

## New repo or app

Before the first child of a new repo, follow [references/new-repo.md](references/new-repo.md).

## Overnight

When the user is away, make minor engineering calls yourself and log each for the summary. Hold product, security and destructive decisions for their return.
