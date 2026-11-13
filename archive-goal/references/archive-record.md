# <full-goal-id> — archive record

Archived: <date> — <cancelled | transferred | abandoned>; <user approval reference>.
This is a local execution archive, not a statement that the issue was fixed or merged.

## Location and ownership
- Source ticket / latest read timestamp / current owner / state:
- Original project and goal path:
- Current archive path:
- Active-project index:

## Preserved repositories
For each repository, record:
- Original worktree path and source repository identity.
- Branch, full HEAD and recorded base.
- Snapshot path and self-contained bundle ref.
- Staged/unstaged/untracked state and approved exclusions.
- Recovery verification result and location of verification.json / SHA256SUMS.
- Worktree removed or retained; branch retained or separately approved deletion.

## Recovery
Verify the snapshot checksums. Restore the bundle into a new empty directory without network or hooks, checkout its recorded ref/HEAD, apply staged.patch using git apply --index, then unstaged.patch using git apply. Skip empty patch files. Restore untracked/ without following external symlinks. Compare the restored state with manifest.json and verification.json. Restore environment/dependencies separately through the Area's setup instructions; secrets are not in the snapshot.

Do not run old tests, migrations, services or deployment commands merely to inspect the archive. Reactivation requires a new user request.

## Verification and unresolved work
- Verified results, exact commits and who verified them:
- Worker-reported results not independently verified:
- Known failures, safety limitations and external state not verified:

## Execution stopped
- Agents/tabs stopped or retained:
- Processes/services stopped, data retained and containers/ports:
- No external changes, or list separately approved changes:

## Historical material
Previous snapshots/notes are preserved at <paths>. Historical paths within them describe the original environment; use the mapping above rather than altering their checksummed contents.
