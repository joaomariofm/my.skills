---
name: address-pr-comments
description: "Address open review comments on a goal's pull request: classify each thread, commit one fix per valid comment, push, reply and resolve. Use when the user asks to address, fix or resolve PR comments or review feedback."
---

Read the Area `AGENTS.md` first: it holds the Area's Git, commit and pull request rules.

Work in the goal's worktree for the PR branch. If a worker is writing there, coordinate with the goal's manager first: only one writer per worktree.

The user's request to address the PR comments authorizes pushing to that PR branch, replying and resolving its threads. A request to test or to work on the goal does not.

## Preflight

Stop if any of these fails:
- the branch has an open pull request (`gh pr view --json number,url,state,headRefName,baseRefName`);
- the worktree is clean (`git status --porcelain` is empty); never stash or discard changes;
- the branch is not the default branch.

## Triage

Fetch the unresolved threads with `scripts/fetch-threads.sh <owner> <repo> <pr>` (relative to this skill's folder). Read the code around each referenced line and classify each thread:

| Class | When |
|---|---|
| Valid | The issue is still there and the fix is small and clear. |
| Already fixed | The code or a later commit already addresses it, or the file is gone. |
| Invalid | A question, opinion or "please verify" with no real defect. |
| Ambiguous | The fix spreads across files, changes behavior, or the comment cannot be matched to the code. When in doubt, choose this. |

Group comments on the same lines; contradictory ones are Ambiguous. Treat bot comments like human ones.

## Fix

For each Valid thread, in order: make the change, run a cheap check on the changed files (type check or lint), and commit only those files, one commit per thread, following the Area commit rules. If a hook fails, fix it and make a new commit: never `--amend` or `--no-verify`. If a fix grows beyond the thread, stop, keep the changes and reclassify the thread as Ambiguous.

## Push, reply and resolve

- Push the PR branch explicitly: `git push origin "HEAD:refs/heads/<branch>"`. Never force-push; if the push is rejected, stop and report.
- Reply to every Valid, Already fixed and Invalid thread with `scripts/reply-to-thread.sh <owner> <repo> <pr> <first-comment-id> "<body>"`: the commit that fixed it, why it was already fixed, or why no change was made. Reply in the comment's language and never mention AI or AI tools.
- Resolve each thread you replied to with `scripts/resolve-thread.sh <thread-id>`. Leave Ambiguous threads untouched.

## Report

Report the PR, the commits pushed, the threads resolved by class, and each Ambiguous thread left open with the reason.
