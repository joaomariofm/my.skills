---
name: run-local-repository
description: "Start or inspect a repository's local services in Ghostty tabs, from a goal's worktree, using the Area's run commands and ports. Use to run, start or check a frontend, backend or app locally."
---

Read the Area `AGENTS.md` first: it points to the Area development docs, the source of each repository's run commands, ports, env notes and health checks. Never guess a command or a port.

## Resolve what to run

- Run from the goal's worktree. Use the stable source repository only when the user explicitly asks for a run outside a goal.
- Start every process the docs list for the requested app, not just one of them.
- Use the exact command from the docs, including any runtime pinning they require (for example a command-scoped `PATH` for a Node version).
- Inside Ghostty on macOS (`TERM_PROGRAM=ghostty`), run each service in its own Ghostty tab with `scripts/ghostty-tab.sh`, as below. Elsewhere, use the harness's own way of running long-lived processes (a background task) and keep the same inspect, readiness and report rules.

## Ghostty tabs

`scripts/ghostty-tab.sh` (in this skill's folder) drives Ghostty through AppleScript:

- `list`: one tab-separated line per tab: window id, tab id, selected, tty, working directory, title.
- `start --label <label> --cwd <worktree> --log <file> -- <command>`: opens a tab named `<label>` in the caller's Ghostty window without taking focus, types the command into the tab's login shell and appends its output to `<file>`. Prints the tab id.
- `stop <tab-id>`: sends Ctrl-C to the tab, then closes it.

Ghostty cannot read a terminal's screen through AppleScript, so the log file is how you read output. Keep logs outside the repository and the goal's `references/`: use `${TMPDIR}run-local/<goal-folder>/<service>.log`. Label tabs `<Repo> <goal-id>` (for example `AdaptiveFrontend sc-14272`) so they can be found again.

## Inspect first

- `ghostty-tab.sh list`: reuse a tab already running this service from the same worktree instead of starting a duplicate.
- `lsof -nP -iTCP:<port> -sTCP:LISTEN`: if the port is busy, identify the process and its working directory (`lsof -a -p <pid> -d cwd`). Reuse it only if it is this service from this worktree; otherwise stop and ask.
- Never kill another goal's or Area's process, change ports by editing tracked files, or point the app to a different database.
- Stop only services this goal started, after identifying their tab and process.

## Start

For each process:

1. `ghostty-tab.sh start --label "<Repo> <goal-id>" --cwd <worktree> --log <log> -- '<exact command from the docs>'`, and keep the printed tab id.
2. Wait for readiness: the ready text from the docs in the log, or the docs' health check, polled with a timeout (a Monitor until-loop, or `curl`/`lsof` in a bounded loop). Read errors with `tail -n 80 <log>`. Do not retry a failed start automatically.

Setup failures (missing generated clients, private package auth) are not product bugs: report them and do not change repository code to make the app boot. No migrations, seeds or production writes without explicit approval, and never print credentials.

## Report

Report each service's tab label and id, worktree, commit, command, URL, log path and readiness or error. A running service is not product acceptance.

If the docs were wrong or missing something (a command, port, env variable or setup step), propose the fix to the user.
