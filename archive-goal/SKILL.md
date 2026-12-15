---
name: archive-goal
description: "Archive cancelled, transferred or abandoned goals: preserve and verify local work, stop execution and move records to the Area archive. Use for unfinished work, not merged-goal cleanup."
---

Read the Area `AGENTS.md` first; its paths, Git and permission rules take precedence. **Archived is not completed or fixed.** Use `clean-up-goal` for merged work.

## 1. Inspect and agree

Read `GOAL.md`. Identify the exact goals, owners, worktrees, branches/HEAD/base, staged/unstaged/untracked and ignored files, agents and services. Read tracker state without changing it.

Present source/destination paths, snapshot exclusions, shutdown and cleanup actions. Get approval before moves/removals. Stop on ambiguous ownership, unique unpreserved files or destination conflicts. Never overwrite existing archives.

## 2. Stop execution

Stop only this goal's identified agent sessions and services, and verify no background task is writing to the worktrees. Do not close other goals' sessions or tabs, or delete service data, without approval.

## 3. Preserve and verify

Default destination: `<archive-root>/goals/<project>/<goal-id>-<slug>/`.

Keep `GOAL.md`, `ARCHIVE.md` and existing evidence. For each worktree, create `snapshots/<date>/<Repo>/` containing:

- `repository.bundle`: self-contained goal branch/HEAD history, not all repository refs.
- `staged.patch`, `unstaged.patch`: separate binary-safe diffs.
- `untracked/`: relevant files with paths, modes and symlink targets preserved.
- `manifest.json`: source, branch, HEAD/base, status and exclusions.
- `verification.json` and `SHA256SUMS`: recovery result and hashes of finalized files.

Planning-only goals need no snapshots. Exclude credentials, `.env`, sensitive logs, dependencies and generated files; inspect ignored files before discarding them. Unique or unrecoverable content blocks removal. Do not follow external symlinks. Bundled Git history is not guaranteed secret-free.

**Prove recovery:** verify checksums/bundle, restore into an independent temporary repository with hooks disabled and no network, apply staged then unstaged patches, and restore untracked files. Compare HEAD, diffs, status, contents and modes with the original. Record results. A bundle check alone is insufficient.

LFS, submodules, nested repositories and other unsupported states need separate preservation/verification; stop cleanup if incomplete. Never reset, stash or commit user work to simplify archiving.

## 4. Clean up and record

After successful recovery verification and approved cleanup:

- Recheck the original state; any change invalidates the snapshot.
- Before removing a worktree, run the Area's teardown profile for its repository if one exists (`docs/development/<Repo>/teardown-worktree.sh`, see `clean-up-goal`); it deletes local service data such as the goal's database, so it needs the same approval as the removal.
- Remove exact worktrees with `git worktree remove`. Dirty removal using `--force` requires explicit approval. Retain unmerged branches unless their deletion is separately approved; no remote deletion or global pruning.
- Move records to the agreed destination without overwriting historical evidence. If retaining and moving a worktree, run `git worktree repair` immediately and verify its state.
- Add `Archived: <date> — <reason>` and the archive location to `GOAL.md`; require a new request to resume.
- Use `references/archive-record.md` for `ARCHIVE.md`: ownership, paths, preserved state, restore instructions, verification, risks and cleanup.
- Update the project's `ARCHIVED-GOALS.md` and live local references. Preserve historical paths with a mapping; leave other goals and sprint status untouched.

Report paths, verification, removed/retained state and blockers. No automatic tracker changes, push, PR, merge or deployment. Respect review-before-commit instructions.
