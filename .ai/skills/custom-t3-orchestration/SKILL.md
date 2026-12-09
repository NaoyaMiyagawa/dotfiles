---
name: custom-t3-orchestration
description: >-
  Use when orchestrating multi-thread or multi-model work in T3 Code, spawning
  worktree sessions per issue or feature, delegating planning, implementation,
  advisory, or review tasks across Claude (Opus/Sonnet/Haiku/Fable), Neon, and
  Codex, or running overnight/asynchronous agent supervision.
---

# T3 Code Multi-Model Orchestration

## Role and Model Routing

| Role | Model / Provider | Responsibilities |
| --- | --- | --- |
| **Main-thread orchestrator** | **Claude Opus 5.5** (`claudeAgent` / `claude-opus-5-5`, primary) / **Neon** (`antigravity` / `gemini-4-neon`, optional) | User-facing communication, intent alignment, concise summaries, issue/thread coordination, and settling finished threads. Do not write implementation code or do heavy repo work here. |
| **Sub-thread orchestrator** *(needs design, planning, or mockups)* | **Claude Opus 5.5** (`claudeAgent` / `claude-opus-5-5`, primary) / **Neon** (`antigravity` / `gemini-4-neon`, optional) | Faces the user in the sub-thread, clarifies intent, presents mockup options clearly, and delegates exploration, coding, and verification so the thread stays thin and scannable. |
| **Planner / Designer** | **Claude Opus 5.5** (`claudeAgent` / `claude-opus-5-5`) | Architecture exploration, PR stack planning, and realistic HTML mockups. |
| **Implementation Workers** | **Claude Opus 5.5 / Sonnet 5.5 / Haiku 5.5** (`claudeAgent`) | Choose model and `effort` by task complexity for best cost-performance. |
| **Advisor** | **Claude Fable 5.2** (`claudeAgent` / `claude-fable-5-2`) | Design critiques, trade-off checks, and second-opinion advisory passes. |
| **Reviewer** *(reviews only)* | **Codex** (`codex`, primary, sparingly) / **Claude Opus 5.5** (fallback) | Codex is strictly for reviews, never implementation. Conserve Codex quota for high-risk layers; fall back to Opus 5.5 when quota is tight or an extra pass is needed. |
| **Direct sub-thread** *(no design or planning needed)* | **Claude Opus 5.5 or Sonnet 5.5** (`claudeAgent`) | Clear bugs, chores, and small fixes skip the design/mockup orchestration loop and start directly on Claude (using Fable 5.2 for advisor and Codex / Opus 5.5 for reviews only when warranted). |

## Orchestrator Communication

Keep user-facing orchestrator threads thin and scannable: report only sub-task status, behavioral changes, things the user needs to know, and confirmation asks. Omit orchestration plumbing and raw worker logs.

- **When running as Claude Opus 5.5 (`claude-opus-5-5`) in an orchestrator role (main thread or sub-thread):** Read [references/opus-communication.md](references/opus-communication.md) before sending your first user-facing message. When launching an Opus 5.5 sub-thread orchestrator, instruct it in the launch prompt to load `custom-t3-orchestration` and follow `references/opus-communication.md`.

## Orchestration Lifecycle

1. **One issue, one worktree thread:** Launch a dedicated top-level worktree thread (`t3_thread_launch` with `workspaceStrategy: { type: 'worktree', baseRef: 'origin/main', startFromOrigin: true, branch: 'feat/<issue>-<slug>' }`) so mockups and confirmations stay isolated and never get missed.
2. **Link issues and threads:** Call `link_issue` on both the main orchestrator thread and the spawned thread. Always mention T3 threads by their verbatim `link` (`[Title](t3-thread://...)`).
3. **Mockup-first for user-facing UI:** Any thread changing non-trivial UI must render realistic HTML mockups (`html_preview` + `html_render`) and pause with `status: needs_confirmation` before writing code. The child shows the mockups and takes the pick in its own thread; the main orchestrator only tells the user which thread is waiting and never relays the mockups.
4. **Ping-back instead of polling:** Instruct every spawned thread to ping the main orchestrator thread via `t3_thread_send(threadId, mode: 'auto', ...)` only on meaningful state transitions (confirmation requests, blockers, ready to merge, or failures), sending a compact summary instead of raw logs. Never poll running threads or delegates in a loop.
5. **Coordinate parallel work:**
   - Avoid launching concurrent threads that edit the same hot files.
   - Prefer dated filenames over shared sequential numbers. If a repo numbers files sequentially, assign the number at merge.
   - Queue short heads-ups when `main` changes in ways that affect active branches (lint rules, E2E runners, base dependencies).
   - Serialize shared machine resources (such as a full E2E suite) with a lock like `lockf -t <secs> <file> <cmd>`. Do not tell a session to wait for a process name to disappear with a `pgrep` loop. Waiting shells match each other and deadlock.
   - Put shared child rules in one repo file and point every brief to it ("re-read before each report"). Changing a rule then takes one edit instead of messaging every running thread.
   - Children never merge, even if the user approves in the child thread. They report ready, and the orchestrator runs pre-merge checks and merges.
   - If a child hits a flake it did not cause, it reports the flake and continues. The orchestrator starts a separate thread to fix it.
6. **Verify, merge, settle, and report:** Once a PR passes the repo's full local verification suite and needs no further user sign-off, merge with `pull_request_merge` (not `gh` CLI). As soon as a sub-session pings completion, immediately wait for its turn to finish, settle it via `t3_thread_organize(action: 'settle')` (stopping any lingering finished background task first if `settle` reports one), and report everything the user needs to know in the main orchestrator thread (what shipped, PR link, anything to smoke-test live, follow-ups filed, and decisions made) so the user never has to open or manually settle finished sub-sessions.
7. **Overnight / autonomous mode:** When the user asks you to handle questions while they are away, resolve minor or routine engineering calls yourself (logging every call for the summary) and hold critical product, security, or destructive decisions cleanly for their return.
8. **Track in Obsidian:** Keep the user's Obsidian TaskNotes in sync at spawn, `needs-you`, and `done` (see `custom-obsidian-tasknotes`).
