---
name: detail-goal
description: "Plan a goal collaboratively: discuss scope, acceptance criteria and affected repositories, then record the approved plan in a single GOAL.md. Use to plan, detail or scope a goal."
---

# Detail Goal

Conversation first. Discuss scope and acceptance criteria before writing anything. Record the plan only after the user approves it or explicitly asks for a draft; a draft is not approval to implement.

Read the Area `AGENTS.md` before planning: it defines where goals live and holds the Area's Git and external tracker rules.

## Resolve and discuss

- Identify the project, the goal and its source ticket (if any), and the affected repositories. Read existing plans, code and notes before proposing anything.
- If the goal already exists, update its plan; never overwrite recorded progress.
- Agree on scope and out-of-scope, acceptance criteria, dependencies and how the result will be verified. Record open questions instead of guessing.

## Record the plan

Create the goal folder where the Area `AGENTS.md` defines it; if the project does not exist yet, stop and ask. Write a single `GOAL.md` with:

- Objective and source ticket
- Scope and out-of-scope
- Acceptance criteria
- Repositories and branch base
- Dependencies
- Verification
- Open questions

Do not split the goal into task files. How the work is broken down and ordered is decided during execution, following the Area commit rules.

When the user approves the plan, add `Approved: <YYYY-MM-DD> — <reference to the user's approval>` to `GOAL.md`. Never add it without an explicit approval. A scope change needs a new approval line.

## External tracker

Skip this if the Area `AGENTS.md` names no external tracker.

Otherwise, once the plan is approved, record it in that tool using the Area's ticket templates and rules: update the source ticket if there is one, or create a new one. Show the user the content before creating or changing anything.

## Handoff

Planning ends here: do not create branches, write code or start implementation. Report the `GOAL.md` path, whether the plan is approved or still a draft, open questions and any external change made (such as a ticket created or updated). Implementation starts with `work-on-goal` when the user asks for it.
