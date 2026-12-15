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
| Orchestrator, planner, designer | Claude Opus 5.5 (`claudeAgent` / `claude-opus-5-5`) |
| Implementation child | Use Opus 5.5 by default. Use Sonnet 5.5 or Haiku 5.5 for chores. Use Fable 5.2 only when the user names it. |
| Second opinion on a design | Fable 5.2 or Neon (`antigravity` / `gemini-4-neon`). Launch Neon in `auto-accept-edits`: its `auto` asks before every file write. |
| Code review | Follow `~/dotfiles/.ai/docs/CODE-REVIEW.md`. Codex reviews only and never implements. |

## Starting a child

1. File the issue. Create its TaskNote (`custom-obsidian-tasknotes`).
2. Pull the default branch. The new worktree starts from the orchestrator checkout's current commit.
3. Write the brief per [Briefs](#briefs).
4. Call `t3_thread_launch` with `workspaceStrategy: {type: "worktree", baseRef: "origin/<default>", startFromOrigin: true, branch: "feat/<issue>-<slug>"}`, the orchestrator's runtime mode, an explicit model, and `notifyOnCompletion: true` as a backup wake. A ticket-sized child is a top-level thread so it shows in the user's sidebar. Do not use `delegate_task` for it: delegate children are sub-agents and never appear in the sidebar.
5. Call `link_issue` on the child thread.
6. Call `t3_thread_group` on the child thread with the orchestrator's group (`{id, name}` from the repo handover), so the user sees the orchestrator and its children together.

Children report by `t3_thread_send` to the orchestrator thread id given in the brief. Do not poll them. Work a child starts for itself (fresh verify, reviews, exploration) uses its native sub-agents, which stay out of the sidebar.

Mode trap: a thread cannot message, settle, or start a thread in a broader runtime mode than its own. An Auto orchestrator cannot settle a full-access child. A full-access orchestrator cannot receive messages from Auto children. Keep the orchestrator and all children in the same runtime mode. When the user switches the orchestrator's mode, the user may need to settle children started before the switch.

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
4. The repo's hard boundaries in one short list (security, write paths, test data), even when the repo rules file already lists them. Children skim files; they do not skim briefs.

Never point a brief at a scratchpad or `/tmp` file. Cleanup can clear those paths while children still run.

## Merging

When a child reports ready:

1. Run the repo's merge check. Confirm that the suite passed on the exact head SHA you are merging and that a review file exists for that head. If the check returns "rerun suite" or "conflict", call `t3_thread_send` to tell the child to rebase.
2. Call `pull_request_merge` with squash and `expectedHeadSha`.
3. Settle the child (`t3_thread_organize settle`) and set its TaskNote to done.
4. Pull the default branch, then sweep the app's dev log for new errors. For each new error, file an issue and start a child without asking the user.
5. Post unfixed review notes to the repo's running notes issue.
6. Save each lasting lesson from the child's report: gotchas and working habits to the project's memory, specs and decisions to the wiki (`custom-obsidian-wiki-write`). Update an existing note before adding one. Drop anything the code, git history, or repo rules already record.

Children never merge, even when the user approves in the child thread.

## Replies

Read [references/opus-communication.md](references/opus-communication.md) before writing the first user-facing message. Open every merge reply with "I merged <PR title link> as <short commit link>". Follow it with **Changes**, the suite table with per-step times, **Building now**, and **Waiting on you**. Put any approval question in its own final paragraph.

## New repo or app

Before starting the first child in a new repo, follow [references/new-repo.md](references/new-repo.md).

## Overnight

When the user is away, make minor engineering calls yourself and log each call for the summary. Hold product, security, and destructive decisions until the user returns.
