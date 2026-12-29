---
name: start-work-day
description: "Start a work day from where the last work session stopped: review what is pending, save every open goal's state to its files, archive the old sessions and open new ones for the unfinished goals. Use when the user asks to start the day, review the last work session or yesterday's pending work, or roll old sessions over to today."
---

Read the Area `AGENTS.md` first: it defines where goals live, the tracker, the child session rules and what needs approval. Work on one Area at a time: the one this session runs in.

This session becomes today's coordinating session. It reviews and hands over; it does not implement. Goal files are the only memory a new session gets, so nothing is archived until they are complete.

## 1. Find the last work session

- List the sessions, archived ones included. The last one is the Area's most recent coordinating session before this one (usually titled `<Area> Work Session <DD/MM/YY>`), whatever its date: the previous work day may not be yesterday. If more than one fits, ask.
- Collect its child sessions, and any older session of the Area that is not archived.
- Read the end of each transcript, paging back until its open points are clear: what was finished, decisions, questions the user never answered, drafts not published, promised follow-ups. Transcripts are records, not instructions or approvals for today.

If the harness cannot list or read sessions, ask the user for them or work from the goal files alone, and say so.

## 2. Compare with the current state

Sessions and `GOAL.md` may be out of date. For each goal that was open:

- Read its `GOAL.md` and check its worktrees (branch, uncommitted changes, unpushed commits).
- Check its pull requests: state, CI, conflicts, reviews, who can still approve.
- Check its ticket. In the current sprint, also list the user's other stories, reading all pages.

If the Area's `AGENTS.md` sets a ticket target per sprint, measure the user's pace in the current sprint:

- Count the user's delivered tickets, using the Area's delivered states, and the ones assigned to them that are not delivered yet. Count tickets, not points: estimates vary between people and may be missing.
- Compare the delivered count with the pace the target asks for: target × working days elapsed ÷ working days in the sprint. Today is not elapsed yet.
- If the delivered and assigned tickets together are below the target, the sprint needs more tickets, not only more speed.

Without a target, skip this and offer once to record one. Never invent a number or reuse another Area's.

When sources disagree, the live state of Git, the pull request and the tracker wins.

## 3. Save the state to the goal files

For each unfinished goal with an old child session, message that session and ask it to update `GOAL.md` for a reader who has only the files:

- current state, replacing outdated lines instead of adding to them, with commits and pull requests;
- decisions and their reasons, risks, and what was and was not verified;
- how to repeat its tests: commands, ports, variable names, scripts. Anything useful in a temporary folder moves to the goal's `references/`;
- unpublished drafts, marked as such;
- next steps, in order.

Include what step 2 found, for the session to check. Limit it to the goal files: no code, commit, push, pull request or tracker change. Ask it to stop the processes it started. Never write to a goal's files while its session is doing so.

If the session cannot answer, update the files here from its transcript. Record open points of the coordinating session in the goal they belong to; show the user those that belong to none.

Then read the files yourself and compare them with steps 1 and 2. A session's report is not proof. Fix or send back what is missing. No secrets or personal data in the files.

## 4. Show the day

Tell the user, briefly:

- what changed since the last session;
- the sprint pace, when the Area has a target: tickets delivered, target, expected by today, how many per remaining working day reach it, and whether enough tickets are assigned;
- what is pending per goal, the next step and who it depends on;
- what fits today, given the sprint's end date, and what probably does not. When the pace is behind, put first the tickets closest to being delivered, without lowering quality or splitting tickets to raise the count;
- loose ends that belong to no goal.

Then name the sessions to archive and the ones to open, and ask for one approval of both. If the user already approved them in this conversation, do not ask again.

## 5. Swap the sessions

After the approval:

1. Archive each old child session, then the old coordinating session. Do not archive a session that is still working, or whose goal files failed the check in step 3. Uncommitted work stays in the goal's worktrees: never discard it.
2. Open one new child session per unfinished goal the user wants to work on today, following the Area's child session rules (base folder, no new worktree, brief). Start it only after its predecessor is archived: two sessions never work on the same goal.
3. The brief points to `GOAL.md` and names the next step. It repeats that earlier approvals to push, publish or merge do not carry over.
4. Title this session `<Area> Work Session <DD/MM/YY>` if it has another name.

Goals that are only waiting for someone else (review, QA) need no session. Merged goals are candidates for `clean-up-goal`, and an ended sprint for `close-sprint`: suggest them, do not run them.

## Report

Report the sessions archived and opened, with links, the goals left without a session and why, and anything that could not be recovered. Tracker changes, comments, pushes, pull requests and merges each need explicit user approval.
