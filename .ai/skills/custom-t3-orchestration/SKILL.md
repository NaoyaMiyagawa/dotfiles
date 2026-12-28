---
name: custom-t3-orchestration
description: >-
  Use when orchestrating multi-thread or multi-model work in T3 Code: starting
  a child session per issue, writing child briefs, merging what children
  report ready, setting up orchestration for a new repo or app, or running
  overnight/asynchronous agent supervision across Claude, Neon, and Codex.
---

# T3 Code Orchestration

The orchestrator plans, briefs, merges, settles, and reports. It writes no implementation code. Each child builds one issue on its own branch and reports ready. The orchestrator checks every PR before merging it.

## Models

| Role | Model |
| --- | --- |
| Orchestrator, planner, designer | Claude Opus 5.6 (`claudeAgent` / `claude-opus-5-6`) |
| Implementation child | Use Opus 5.6 by default. Use Sonnet 5.6 or Haiku 5.5 for chores. Implement with Fable 5.2 only when the user names it. |
| Second opinion on a design | Fable 5.2, Codex (per `~/dotfiles/.ai/docs/CODEX.md`), or Neon (`antigravity` / `gemini-4-neon`). Launch Neon in `auto-accept-edits`: its `auto` mode asks before every file write. |
| Code review | Follow `~/dotfiles/.ai/docs/CODE-REVIEW.md`. Codex never implements. |

## Starting a child

1. File the issue. When `$OBSIDIAN_VAULT` is set, create its TaskNote (`custom-obsidian-tasknotes`).
2. Write the brief per [Briefs](#briefs).
3. Call `t3_thread_launch` with `workspaceStrategy: {type: "worktree", baseRef: "origin/<default>", startFromOrigin: true, branch: "feat/<issue>-<slug>"}`, the orchestrator's runtime mode, an explicit model, and `notifyOnCompletion: true` as a backup wake. Ticket-sized children must be top-level threads so they show in the user's sidebar. Do not use `delegate_task` for them: its sub-agents never appear there.
4. Call `link_issue` on the child thread.
5. Call `t3_thread_group` on the child thread with the orchestrator's group (`{id, name}` from the repo handover), so the user sees the orchestrator and its children together.

Children report by `t3_thread_send` to the orchestrator thread id given in the brief. Do not poll them, except for the check in [While the user is away](#while-the-user-is-away). Work a child starts for itself (fresh verify, reviews, exploration) uses its native sub-agents, which stay out of the sidebar. Children render and present UI mockups in their own thread and take the user's pick there; the orchestrator tells the user only which child thread is waiting and never displays or relays child mockups.

Mode trap: a thread cannot message, settle, or start a thread in a broader runtime mode than its own. An Auto orchestrator cannot settle a full-access child. A full-access orchestrator cannot receive messages from Auto children. Keep the orchestrator and all children in the same runtime mode. When the user switches the orchestrator's mode, they may need to settle children started before the switch.

Keep at most three children running on this machine, all projects together, because their builds and tests share its memory. Before each start, count the threads with `createdBy: agent` in `t3_thread_list` (`allProjects: true`, `statuses: ["preparing", "queued", "starting", "running"]`). At three, queue the issue and start it when a child finishes. Children that wait on the user do not count.

Before starting a child, check whether any running child edits the same files. If one does, queue the new issue until that child's PR merges. Serialize shared machine resources (an e2e suite or a device) with a FIFO lock script. Never use a `pgrep` wait loop.

## Briefs

Start every brief with this exact first line:

```
Read ~/dotfiles/.ai/skills/custom-t3-orchestration/references/child-rules.md before anything else, then <the repo's own rules file>.
```

Then include these items in order:

1. The goal in one sentence, the issue link, and the branch name `feat/<issue>-<slug>`.
2. The matching playbook from [references/playbooks.md](references/playbooks.md), copied verbatim.
3. Task-specific context: starting files, the approved mockup, and what is out of scope.
4. The repo's hard boundaries in one short list (security, write paths, test data), even when the repo rules file already lists them. Children skim linked files more often than briefs.

Never point a brief at a scratchpad or `/tmp` file. Cleanup can clear those paths while children still run.

## Merging

When a child reports ready:

1. Run the repo's merge check. Confirm that the suite passed on the exact head SHA you are merging and that a review file exists for that head. If the check returns "rerun suite" or "conflict", call `t3_thread_send` to tell the child to rebase.
2. Call `pull_request_merge` with squash and `expectedHeadSha`.
3. Settle the child (`t3_thread_organize settle`) and, when `$OBSIDIAN_VAULT` is set, set its TaskNote to done.
4. Pull the default branch, then sweep the app's dev log for new errors. For each new error, file an issue and start a child without asking the user.
5. Post unfixed review notes to the repo's running notes issue.
6. Route each lesson in the child's report to one place. Drop anything the code, git history, or rules already record.
   - A fact children need goes in the repo's rules file, by PR, so every model sees it.
   - An orchestrator habit goes to the project's memory.
   - A spec or decision goes to the wiki (`custom-obsidian-wiki-write`) when `$OBSIDIAN_VAULT` is set, else to repo docs.
   - A lesson that comes up a second time becomes an issue for a script or check that enforces it. Delete the prose once that check lands.

Children never merge, even when the user approves in the child thread.

## Replies

Read [references/opus-communication.md](references/opus-communication.md) before writing the first user-facing message. Open every merge reply with "I merged <PR title link> as <short commit link>". Follow it with **Changes**, the suite table with per-step times, **Building now**, and **Waiting on you**. A merge reply ends with any approval question in its own final paragraph; a message that only asks for decisions puts them first.

## New repo or app

Before starting the first child in a new repo, follow [references/new-repo.md](references/new-repo.md).

## While the user is away

Use this when the user says they are going to sleep or leaving and wants work to continue.

1. Reply with the contract (the issues you may start, the done condition, and what you will hold), then start without waiting.
2. Schedule a check with `schedule_task`: every 50 minutes, bound to this thread. Each check compares every running child's latest activity, PR head, and suite result with the previous check. A child waiting on the user or queued for a lock is not stalled. If a child is stalled, message it once. If it is still stalled at the next check, interrupt it and resume it with `t3_thread_send`. If that fails, leave it for the user. Post nothing when no child is stalled.
3. Make engineering calls yourself when they cost no money and can be undone. Log each one as a row in the repo's decisions issue: the call, the reason, and the PR. Create the issue if the repo has none.
4. Hold product decisions, spending, and anything that cannot be undone. Also hold merges that touch auth or permissions, or that delete or migrate data: get those PRs verified and leave them under **Waiting on you**. Exception: when the repo handover says the user is the app's only user, merge verified data changes, but still hold installing or running them on the user's real data.
5. Stop when the done condition is met or everything left waits on the user. Delete the scheduled check, then post one summary: what merged, what you decided, and what waits.
