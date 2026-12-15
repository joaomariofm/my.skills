---
name: clean-up-goal
description: "Clean up a goal after its work is merged: remove its worktrees and merged local branches and mark GOAL.md as completed. Use when the user says a goal or its PR was merged and asks to clean it up."
---

Read the Area `AGENTS.md` first: it defines where goals and source repositories live and the Area's Git rules (remote policy, base branch).

Clean up only when the user says the goal was merged or explicitly approves the cleanup. For unfinished work that is transferred, cancelled or abandoned, use `archive-goal` instead: preserve and restore-test local state, and never mark a handoff as completed.

## Resolve the goal

- Find the goal folder and read its `GOAL.md`. Exactly one goal must match; otherwise stop and ask.
- Find its worktrees with `git worktree list` in each source repository.

## Verify the merge

For each repository of the goal:
- With a remote: find the PR by branch and check it is merged: `gh pr view <branch> --json state,mergedAt,mergeCommit,headRefOid,baseRefName,url`. After a fetch, `git merge-base --is-ancestor HEAD <headRefOid>` in the worktree must succeed, so no local commit was left out of the PR.
- Local-only repositories (per the Area rules): the branch must be included in the local base branch (`git merge-base --is-ancestor <branch> <base>`).

If the merge cannot be verified (no PR found, `gh` unavailable), ask the user to confirm it. If the check shows the work is not merged or a local commit is missing from it, stop.

## Mark the goal completed

Add `Completed: <YYYY-MM-DD> — <PR URL or merge commit, one per repository>` to `GOAL.md`, next to its `Approved:` line. Use the latest merge date; if it is unknown, use today's date.

## Remove the worktrees

First make sure nothing still runs from the goal's worktrees (dev servers, agents). Then, for each worktree:

- If the Area has a teardown profile for the repository, `docs/development/<Repo>/teardown-worktree.sh` in the Area docs, run it from the worktree with `SOURCE_REPO` and `WORKTREE` set. It removes what the setup profile created outside the worktree, such as the goal's local database. If it fails, stop and report; the worktree stays.
- `git -C <source-repo> worktree remove <worktree>`. If Git refuses because of uncommitted or untracked changes, stop and ask. Never `--force` without explicit approval.

Then remove the emptied `worktrees/` folder. Do not run `git worktree prune`: `remove` already clears this goal's metadata, and pruning could drop worktrees of other goals that were moved and not yet repaired.

## Delete merged branches

For each repository, after its worktree is removed:
- Delete the local goal branch with `git branch -d <branch>`.
- If it refuses only because the PR was squash- or rebase-merged, and "Verify the merge" confirmed the PR was merged with every local commit included, use `git branch -D <branch>`. Otherwise keep the branch and report why.
- Never delete remote branches unless the user asks for that branch and it is theirs.

## Report

Report the worktrees removed, the branches deleted (noting any removed with `-D` after a squash or rebase merge) or kept and why, and the `Completed:` line.

Never delete the goal folder or anything else in it. If files from older workflows remain (such as `coordination/`, `setup/` or `WORKTREES.md`), list them and ask before removing them.
