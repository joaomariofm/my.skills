---
name: run-local-repository
description: "Start or inspect a repository's local services in Herdr tabs, from a goal's worktree, using the Area's run commands and ports. Use to run, start or check a frontend, backend or app locally."
---

Read the Area `AGENTS.md` first: it points to the Area development docs, the source of each repository's run commands, ports, env notes and health checks. Never guess a command or a port.

## Resolve what to run

- Run from the goal's worktree. Use the stable source repository only when the user explicitly asks for a run outside a goal.
- Start every process the docs list for the requested app, not just one of them.
- Inside Herdr (`HERDR_ENV=1`), run each service in its own Herdr tab as below; `herdr --skill` prints the CLI reference. Outside Herdr, use the harness's own way of running long-lived processes and keep the same inspect, readiness and report rules.

## Inspect first

- `herdr tab list --workspace "$HERDR_WORKSPACE_ID"`: reuse a tab already running this service from the same worktree instead of starting a duplicate.
- `lsof -nP -iTCP:<port> -sTCP:LISTEN`: if the port is busy, identify the process and its working directory. Reuse it only if it is this service from this worktree; otherwise stop and ask.
- Never kill another goal's or Area's process, change ports by editing tracked files, or point the app to a different database.
- Stop only services this goal started, after identifying their tab and process.

## Start

For each process:

1. `herdr tab create --workspace "$HERDR_WORKSPACE_ID" --cwd <worktree> --label <service> --no-focus`, and take the pane id from `.result.root_pane.pane_id`.
2. `herdr pane run <pane-id> "<exact command from the docs>"`.
3. Wait for readiness with `herdr pane wait-output <pane-id> --match "<ready text>" --timeout <ms>` or the health check from the docs. Read errors with `herdr pane read <pane-id> --source recent-unwrapped --lines 80`. Do not retry a failed start automatically.

Setup failures (missing generated clients, private package auth) are not product bugs: report them and do not change repository code to make the app boot. No migrations, seeds or production writes without explicit approval, and never print credentials.

## Report

Report each service's tab, worktree, commit, command, URL and readiness or error. A running service is not product acceptance.

If the docs were wrong or missing something (a command, port, env variable or setup step), propose the fix to the user.
