---
name: set-up-goal
description: "Create or reuse the git worktrees of an approved goal and prepare their environment (env files, dependencies). Use to set up a goal's workspace before implementation."
---

Read the Area `AGENTS.md` first: it defines where goals, worktrees and source repositories live, and the Area's Git rules (remote policy, branch base and naming).

## Resolve the goal

- Find the goal folder and read its `GOAL.md`. Exactly one goal must match; if none or several match, stop and ask.
- The plan must have an `Approved:` line. Without it, stop: the goal needs planning first (`detail-goal`).
- Take the repositories and branch base from the plan, and the branch names from the Area rules. Ask if anything is ambiguous or contradicts the request.
- Run `git worktree list` in each source repository: reuse any worktree already set up for the goal, even at a nonstandard path. Never create a duplicate checkout.

## Preflight

For each source repository:
- Run `git status --short --branch`. If there are uncommitted changes, stop and ask: the new worktree starts from committed history and will not include them.
- Fetch only if the Area allows remote Git and a new branch needs a fresh remote base.
- If the destination folder already exists but is not a worktree of this repository, stop and ask.

## Create the worktrees

For each repository without a worktree for the goal, create one where the Area defines it:
- Existing branch: `git -C "$REPO" worktree add "$DEST" "$BRANCH"` (a branch that exists only on the remote is tracked automatically).
- New branch: `git -C "$REPO" worktree add "$DEST" -b "$BRANCH" "$BASE"`.
- If the branch is already checked out elsewhere, stop and ask; use `--force` only with explicit approval.

## Bootstrap

Prepare each new worktree, and a reused one only if its dependencies are missing or its dependency manifests changed:

- If the Area has a setup profile for the repository, run it from the worktree with `SOURCE_REPO` and `WORKTREE` set. A setup profile is `docs/development/<Repo>/setup-worktree.sh` in the Area docs; the Area's `docs/development/README.md` lists them. An Area without `docs/development/` has none.
- Otherwise, copy the untracked `.env` files from the source repository into the worktree (skip templates such as `.env.example` and files that already exist), then install dependencies with the lockfile's package manager without changing the lockfile. If there is no lockfile, do not install: report it.
- Never read or print the contents of `.env` files or other secrets.
- If setup fails, keep the worktree, stop and report the issue.
- Do not create or edit Area setup profiles unless the user asks.
- Beyond what the setup profile does, do nothing else: no migrations, seeds, database resets, app starts or logins.

## Handoff

Setup ends here: do not write code or start implementation. Confirm each worktree is on the expected branch (`git -C "$DEST" status --short --branch`), then report, per repository: the worktree path, branch and base, whether it was created or reused, and how it was set up (Area profile or fallback) with the result. Add any warnings. Implementation starts with `work-on-goal` when the user asks for it.

## Safety

Never delete, overwrite, reset or clean up existing directories, branches or worktrees, including uncommitted work in a reused worktree, without explicit approval.
