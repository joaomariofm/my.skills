---
name: prepare-local-tests
description: "Prepare a goal's worktrees for local testing, start the services the tests need and report exactly which commits were tested. Use to test a goal or its latest changes locally."
---

Read the Area `AGENTS.md` first: it points to the Area development docs (setup, run commands, ports and env per repository).

Tests run in the goal's own worktrees. Never create a separate checkout to test.

## Pin the state

For each worktree of the goal:
- Check `git -C <worktree> status --short --branch` and note the commit under test (`git -C <worktree> log -1 --format=%h`).
- If there are uncommitted changes or a merge in progress, stop and ask; never stash, reset or abort them. Test a dirty state only if the user explicitly asks, and say so in the report.
- If a worker is writing in the worktree, agree on a pause with the goal's manager first: a commit during the test invalidates it.

## Prepare

- Check that dependencies are installed. If they are missing or the manifests changed, follow the `set-up-goal` bootstrap for that worktree.
- Start the services the tests need with `run-local-repository`.
- No migrations, seeds, database resets, auth bypass or production operations without explicit approval. Logins and 2FA stay with the user.

## Test and report

- Run the requested checks and tests. Do not fix product code here: findings go back to the goal's manager or to the user.
- Report the tested commits (at least 8 characters of each SHA), the commands and their results, the URLs of running services, any dirty-state limitation and what still needs manual verification.
- Results apply only to the tested commits: once the code changes, they no longer count.
