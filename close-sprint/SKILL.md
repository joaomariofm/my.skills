---
name: close-sprint
description: "Close a finished sprint: carry the user's open goals to the next sprint, clean the finished ones, archive the sprint and clean its leftover worktrees and branches. Use when the user says a sprint ended, asks to close, archive or roll over a sprint, or asks to clean a closed sprint's branches."
---

Read the Area `AGENTS.md` first: it defines where projects and goals live, the Area's tracker and its Git rules. Local-only repositories never fetch, push or delete remote branches.

Close a sprint only when the user says it is finished or explicitly approves the close. Run the whole procedure in one go; do not stop after the archive. If the sprint is already archived and the user only asks to clean its branches, run only step 9.

## Layout

- A sprint is a project folder `~/Documents/1. Projects/<prefix>-sprint-<N>/` with a `.project.yml` (`name`, `title`, `status: active`, `kind: sprint`, `areas: [<Area>]`). Its goals are subfolders, each with its own `worktrees/`. Problems found during the sprint are kept in its `RETRO.md`, one section per topic with `- [ ]` items to settle at the close.
- The Area sees its active projects through links in `~/Documents/1. Projects/.area-index/<Area>/<project>`, pointing to the project folder.
- Closed sprints go to `~/Documents/4.Archive/<Area>/<sprint>`.
- Individually archived unfinished goals follow `archive-goal` and the Area archive root, normally `<archive-root>/goals/<project>/<goal>`. They are not completed goals. Preserve the sprint's `ARCHIVED-GOALS.md` links; do not merge those archives into the sprint or treat their retained branches as cleanup leftovers.

## Ownership

Only the user's own work is touched. Resolve the current user with `gh api user --jq .login` and ticket owners through the tracker. A ticket, branch, worktree or pull request is someone else's when its PR author or tracker owner is another person, or when ownership cannot be confirmed: never change, delete, close or reopen it, and list it in the report. A request to "clean everything" does not change this. Deleting a remote branch closes its open pull request, so it counts as touching that pull request.

## 1. Inventory

- Find the active sprint (`status: active`, `kind: sprint`). If more than one is active, ask.
- List its goals and read each `GOAL.md` (source ticket and tracker), plus `ARCHIVED-GOALS.md` if present. Already archived goals stay archived; do not carry them over or resume them. If a goal is only marked archived in place, follow `archive-goal` with approved preservation/cleanup before moving the sprint.
- Map every worktree of the Area repositories (`git worktree list`) to a goal of this sprint. Report any worktree outside a goal and ask before treating it.
- Read the sprint's `RETRO.md`, if present, and list its open retro points: every unchecked item and every topic whose status is still open.

## 2. Carry-over, finished goals and retro

Ask which goals stay open if the user has not said. Check them in the tracker named by `GOAL.md`, and report any other goal whose ticket is still open before treating it as finished. Match ticket ids exactly: a GitHub number is not a Shortcut or Linear id.

Retro: the retro is settled at this close, never carried to the next sprint; the next sprint keeps its own retro, written while it runs. Present the open retro points to the user and settle them one topic at a time, in the order the user picks. For each item the user decides: resolve it now (the change it asks for, with the approvals that change needs), turn the remaining work into a tracker issue (with the user's approval), or drop it. Check items in the sprint's `RETRO.md` and record the outcome on the item; mark each topic resolved when all its items are settled. Never resolve, open an issue for or drop an item without the user's decision.

## 3. Next sprint

If it does not exist, create `<prefix>-sprint-<N+1>/.project.yml` with the same `kind`, `areas` and naming pattern and `status: active`, then add its link to the Area index.

## 4. Move carry-over goals

For each open goal:

1. Make sure nothing runs from its worktrees (dev servers, agents).
2. Move the goal folder into the next sprint.
3. Right after the move, repair each of its worktrees from the source repository with the new path: `git -C <source-repo> worktree repair <new-worktree-path>`. Check that `git worktree list` shows the new path and `git -C <worktree> status -sb` shows the same branch.

Never run `git worktree prune` before every moved worktree is repaired: it would drop their registration. If a repair fails, stop.

## 5. Clean finished goals

For each finished goal, follow `clean-up-goal`. The goal folder stays in the sprint and is archived with it.

## 6. Tracker

Follow the Area tracker rules. Only with the user's go-ahead, close or move the user's own tickets, and only when the ticket matches the one in `GOAL.md` exactly. If the tracker has no sprint or cycle to move a ticket to, do not invent one; say so in the report.

## 7. Delivery report

Before the archive, report what each person delivered in the sprint, so the user can compare their pace with the team's. Read only; change nothing in the tracker.

- **Source:** every item in the sprint's tracker iteration, cycle or milestone (read all pages), with owners, estimate and state. Without a tracker, use the sprint's goals and their `GOAL.md`.
- **Delivered:** development is finished and the item was handed on, even if review or QA may still send it back: in testing, ready for release, released or done. Not delivered: not started, in development, in code review, blocked, returned for fixes, cancelled or archived. Use the Area's mapping of tracker states when `AGENTS.md` or its docs define one; otherwise propose one from the workflow's states, ask the user once, and offer to record it for the Area.
- **Measure:** the tracker's estimate unit (points, hours). An item with several owners splits its estimate equally. Without estimates, count items.
- **Table:** per person, delivered items and estimate, ranked, with the user's row marked. Add the delivered items without an estimate (they lower that person's total) and the estimate left in code review. With a single person, report only their delivery.
- **Limits:** only items in this sprint count, and an item started in an earlier sprint counts whole here.
- Save it as `SPRINT-REPORT.md` in the sprint folder, so it is archived with the sprint.

## 8. Archive

- No `worktrees/` may remain inside the sprint folder. Otherwise finish that goal's cleanup or carry it over.
- Every open retro point has a decision (step 2). Otherwise ask before archiving.
- Set the sprint's `.project.yml` to `status: completed`, move the folder to `~/Documents/4.Archive/<Area>/`, and remove its link from the Area index.

## 9. Clean repositories

Clean what the closed sprint left in each Git repository of the Area, using its goal ids. When running alone, read the ids from the archived sprint and the active next sprint (goal folder names and `GOAL.md` ticket links).

- **Protected:** `develop`, `staging`, `master`, `main` and `development`; branches of the next sprint or of carry-over goals; branches checked out by worktrees that stay; branches retained by an individual goal archive (consult `ARCHIVED-GOALS.md` and its archive records). An unfinished archived branch requires separate exact deletion approval, not closed-sprint cleanup. Match ids only as whole tokens: `1028` must not match `10283`.
- **Inventory:** `git fetch origin --prune` (only if the Area allows remote Git), `git worktree list` and `git branch -vv`. A `prunable` worktree may be a moved carry-over goal not yet repaired: repair it first, and only then run `git worktree prune`.
- **Worktrees:** remove a leftover closed-sprint worktree only if `git status --short` is empty; otherwise stop and ask.
- **Local branches:** delete the user's closed-sprint branches with `git branch -d`. If it refuses only because the work was squash- or rebase-merged, use `git branch -D` when `gh` confirms the user's PR on that branch was merged and the branch tip is the PR head or contained in it. Otherwise keep the branch and report why.
- **Remote branches:** delete one only when it is the user's closed-sprint branch, it has no open pull request, any pull request on it was authored by the user, and its work is in a base branch (contained in it, no unique patch in `git cherry -v <base> <branch>`, or a merged PR whose head is the branch tip). Otherwise leave it and report why. On GitHub, delete it with `gh api -X DELETE repos/<owner>/<repo>/git/refs/heads/<branch>`: `git push origin --delete` runs the repository's `pre-push` hook, which can lint, build and test the whole repository and fail. Elsewhere, use `git push origin --delete <branch>`. If a batch delete fails, retry one branch at a time.

## Report

Report the delivery report summary, the retro points with their outcome (resolved, tracker issue or dropped), the archived sprint, the next sprint and its carry-over goals (with their repaired worktrees), the cleaned goals, tracker changes, per repository the worktrees and branches removed or kept (with the reason), and what was left to its owners.
