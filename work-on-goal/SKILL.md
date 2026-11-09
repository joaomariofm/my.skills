---
name: work-on-goal
description: "Execute or resume an approved goal end to end: set up its worktrees if needed, then coordinate workers to implement and verify it. Use to work on, execute or resume a planned goal."
---

Read the Area `AGENTS.md` first: it defines where goals live and the Area's Git, commit and worker rules.

This is the entry point for implementation. It does not plan: a goal without an approved plan goes back to `detail-goal`.

## Resolve the goal

- Find the goal folder and read its `GOAL.md`. Exactly one goal must match; resolve ambiguous ids with the user and never match a number from another tracker.
- The plan must have an `Approved:` line. Without it, stop and use `detail-goal`.

## Check what already exists

- Worktrees: `git worktree list` in each repository of the plan.
- Agents: `herdr agent list`. If a manager for this goal (`manager-<goal-id>`) is already running in another session, stop: a goal has only one manager. Running workers of this goal are resumed by the manager, never duplicated.
- Unfinished work (uncommitted changes, a merge in progress) stays as it is: never reset, stash or abort it to get a clean start.

## Run

Give the user a short summary (goal, repositories, what exists and what is missing), then continue without asking again:

1. `set-up-goal` for any repository without a worktree or with an incomplete setup.
2. `coordinate-goal`, with this session as the manager; complete its agent/tab naming and verification before delegating.

Push, pull requests, merges, tracker updates and deploys each need explicit user approval.
