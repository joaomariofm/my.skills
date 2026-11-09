---
name: detail-goal
description: "Plan a goal collaboratively: agree on scope, get approval, register its ticket and record GOAL.md. Use to plan, detail or scope a goal."
---

Read the Area `AGENTS.md` first. Its folder, Git and tracker rules take precedence.

## 1. Detail the goal

Identify the project, source ticket and repositories. Read existing plans, code and notes; if the project does not exist, ask. Define objective, scope and exclusions, acceptance criteria, branch bases, dependencies, verification and open questions. Reuse existing plans without losing progress.

## 2. Request approval

Present the plan and, if applicable, the ticket content using the Area's templates. Obtain explicit approval for both the plan and the external change; one does not imply the other. Scope changes need new approval.

## 3. Register the ticket

Skip if the Area has no tracker. After approval, update the source ticket or search for a match before creating one. Keep its full identifier and URL. Report missing access or authorization as blockers; never invent an id.

## 4. Record the local goal

Use the ticket's full id in the folder name, following the Area's convention; without a tracker, use its local naming rules. Write one `GOAL.md` with:

- Objective and source ticket
- Scope and exclusions
- Acceptance criteria
- Repositories and branch bases
- Dependencies, verification and open questions

Record approval as `Approved: <YYYY-MM-DD> — <user approval reference>`; append a new line for scope changes. Do not create task files.

Write an unapproved draft only when requested. If a draft or Area rules require recording before ticket creation, mark the id provisional and reconcile it once the ticket exists; do not hand it off as ready for execution.

For an existing or provisional folder, rename it to match the ticket, preserving contents and progress. Stop on ambiguous ids, an existing destination or active agents/services at the old path. Repair moved worktrees with `git worktree repair`, verify branches, HEADs and uncommitted changes, update local path references and clear the provisional marker.

## Handoff

Report the final path, approval status, open questions, blockers and external changes. Do not create branches or implement: execution starts with `work-on-goal` when requested.
