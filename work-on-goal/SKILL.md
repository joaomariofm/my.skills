---
name: work-on-goal
description: "Work on or resume an approved goal in its goal workspace: set up its worktrees if needed, implement, verify and report against GOAL.md. Use to work on, execute or resume a planned goal."
---

Read the Area `AGENTS.md` first: it defines where goals live and the Area's Git and commit rules.

This is the entry point for implementation. It does not plan: a goal without an approved plan goes back to `detail-goal`.

## Resolve the goal

- Find the goal folder and read its `GOAL.md`. Exactly one goal must match; resolve ambiguous ids with the user and never match a number from another tracker.
- The plan must have an `Approved:` line. Without it, stop and use `detail-goal`.

## The goal workspace

The goal folder is the workspace for everything about the goal:

- `GOAL.md`: objective, scope, acceptance criteria and verification. It is the source of truth; a scope change goes back to the user.
- `worktrees/<Repo>/`: the only place where repository files change. Never work in the stable source repositories.
- `references/`: notes, specs, screenshots, logs, drafts and any other material gathered while working. Create it when needed and keep secrets out of it.

## Prepare

- Run `git worktree list` in each repository of the plan, and `set-up-goal` for any repository without a worktree or with an incomplete setup.
- Unfinished work (uncommitted changes, a merge in progress) stays as it is: never reset, stash or abort it to get a clean start.

Give the user a short summary (goal, repositories, what exists and what is missing), then continue without asking again.

## Implement and verify

How the work is carried out is up to the harness: sequentially or in parallel, alone or with subagents or other sessions. The only constraints:

- Changes stay inside the goal's worktrees and the approved scope.
- Commits follow the Area's Git and commit rules.
- Run the checks from the plan's Verification section, using `run-local-repository` when a check needs running services.

## Report

Report, per acceptance criterion, whether it was verified and how, or what still needs manual verification. Add the commits per repository and open risks. If running or testing hit something the Area development docs or setup profiles got wrong or missed, propose the fix.

Push, pull requests, merges, tracker updates and deploys each need explicit user approval. No destructive database operations.
