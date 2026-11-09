---
name: coordinate-goal
description: "Coordinate the implementation of an approved goal: delegate tasks to worker agents in Herdr, review their commits independently and verify the result. Use after set-up-goal to execute a goal with workers."
---

Read the Area `AGENTS.md` first: it holds the Area's Git, commit and worker rules, including which harness and model workers use.

## Roles

- **Manager** (this session): keeps the overview of the goal (scope and acceptance criteria in `GOAL.md`), decides how to split the work and whether workers run in parallel, reviews every delivery and runs the tests. It never edits product code unless the user explicitly asks.
- **Workers**: each delivers its assigned work in one worktree, in small commits that follow the Area rules, and owns the rework until the manager accepts the delivery.

At most one worker writes in a worktree at a time.

## Start

- Read the goal's `GOAL.md`. It must have an `Approved:` line and its worktrees must exist (`set-up-goal`). Otherwise stop and say what is missing.
- This session must run inside Herdr (`HERDR_ENV=1`); `herdr --skill` prints the CLI reference.
- Before delegating, name both this session's agent and tab `manager-<goal-id>` (at most 32 characters):
  - `herdr agent rename "$HERDR_PANE_ID" manager-<goal-id>`
  - `herdr tab rename "$HERDR_TAB_ID" manager-<goal-id>`
- Verify the agent's `name` with `herdr agent get "$HERDR_PANE_ID"` and the tab's `label` with `herdr tab get "$HERDR_TAB_ID"`. Stop if either differs or a command fails; never fall back to the focused tab.
- Run `herdr agent list`. If workers for this goal are already running (for example, after a restart), continue with them instead of starting new ones.

## Delegate

Decide how to split the work, then for each worker:

1. Open a tab in this workspace at the worktree: `herdr tab create --workspace "$HERDR_WORKSPACE_ID" --cwd <worktree> --label worker-<n>-<goal-id> --no-focus`, and take the pane id from `.result.root_pane.pane_id`. Use a new `<n>` for each worker.
2. Start the worker with the harness and model the Area rules define, passed as that harness's own flags: `herdr agent start worker-<n>-<goal-id> --kind <harness> --pane <pane-id> -- <flags>`. If the Area defines none, ask the user. If the start returns `agent_not_ready` (for example, a trust or login dialog), read the pane and ask the user before answering it.
3. Send the assignment with `herdr agent prompt worker-<n>-<goal-id> "<assignment>"`. It must include:
   - the `GOAL.md` path, the part of the goal this worker owns and how it will be verified;
   - the worktree and branch;
   - the Area `AGENTS.md` path: read it first and follow its Worker Rules;
   - when done or blocked: end with a summary (commits, checks run, open risks), then notify the manager with `herdr agent prompt manager-<goal-id> "worker-<n>-<goal-id>: done"` (or `blocked`). If the notification is rejected because the manager is at a dialog, wait with `herdr agent wait manager-<goal-id> --until idle --until working --until done` and send it again.

## Review and test

When a worker reports, read its summary: `herdr agent read worker-<n>-<goal-id> --source recent-unwrapped --lines 200`. If it does not fit, ask the worker to write it to a temporary file and reply with the path. A `done` state alone is not acceptance.

- **Blocked:** read why. Answer if the plan settles it; otherwise ask the user.
- **Done:** with the worker idle:
  - review its commits (`git log` and diff against the branch base): scope, small logical steps, commit messages that follow the Area rules, and no uncommitted changes left;
  - run the checks and tests from the plan's Verification section in the same worktree, using `run-local-repository` when a check needs running services. Do not repeat an expensive check that passed on unchanged code.
- Send gaps back to the same worker with `herdr agent prompt` and review again when it reports. A change of scope goes back to the user, not to the worker.
- If a prompt or wait times out, read the agent before resending: a timeout does not prove the message was not delivered.

## Finish

When every delivery is accepted:

- Close the worker tabs this session created (`herdr tab close <tab-id>`, with the id from `tab create` or `herdr tab list`). Never close tabs you did not create.
- Report to the user, per acceptance criterion, whether it was verified and how, or what still needs manual verification. Add the commits per repository and open risks.
- If running or testing hit something the Area development docs or setup profiles got wrong or missed, propose the fix to the user.

Push, pull requests, merges, tracker updates and deploys each need explicit user approval. No destructive database operations.
