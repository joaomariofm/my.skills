---
name: set-up-area
description: Set up a new Desktop Area workflow root from a PARA Areas folder (e.g. ~/Documents/2.Areas/<Area>) by creating Desktop/<Area>, links, AGENTS.md, and an <area>-agent Herdr launcher. Use when adding a new Area or repairing an Area setup.
compatibility: macOS (bash 3.2+) and Linux. Requires bash; herdr for launchers; python3 or iconv for accent-free slugs.
---

# Set Up Area

Use this skill when the user wants to add a new Area to the Desktop workflow.

## Folder layout

The workflow follows PARA. Default roots on the user's current machine (macOS):

| Role | Default path | Override |
|---|---|---|
| Areas (source) | `~/Documents/2.Areas` | pass `--source` |
| Projects | `~/Documents/1. Projects` | `PARA_PROJECTS_ROOT` |
| Desktop workflow root | `~/Desktop` | `PARA_DESKTOP_ROOT` |
| Herdr config | `~/.config/herdr` | `XDG_CONFIG_HOME` |

Folder names differ between machines (`2.Areas` vs `2. Areas`). Check the real names with `ls ~/Documents` before assuming; never hardcode them in commands. Below, `<AREAS>` and `<PROJECTS>` mean those roots.

It creates or repairs the Area-level structure:

```text
<DESKTOP>/<Area>/
  AGENTS.md
  projects -> <PROJECTS>/.area-index/<Area>
  repositories -> <AREAS>/<Area>/repositories  # if source exists
  notes -> <AREAS>/<Area>/notes                 # if source exists
  docs  -> <AREAS>/<Area>/docs                  # if source exists
```

There is no Desktop `goals/` folder: each goal lives inside its project folder under `<PROJECTS>/<project>/<goal>/`.

It also creates an Area agent launcher:

```text
~/.config/herdr/launchers/<area-slug>-agent.sh
~/.local/bin/<area-slug>-agent
```

Example:

```text
~/Documents/2.Areas/Cerâmicas
~/Desktop/Cerâmicas
~/.local/bin/ceramicas-agent
```

## Before Changing Anything

Determine:

1. Source Area folder, usually `<AREAS>/<Area>`.
2. Area display name, usually the source folder basename.
3. ASCII slug for commands/session names, e.g. `Cerâmicas` -> `ceramicas`.
4. Which source subfolders exist: `repositories/`, `notes/`, `docs/`.
5. External integration rules:
   - Shortcut-like ticket system
   - GitHub Issues
   - no default provider / ask the user
6. Whether to create the `<area-slug>-agent` Herdr launcher.

Ask if the source folder, Area name, slug, or external integration policy is ambiguous.

## Workflow

The helper script (step 6) does steps 2–4 in one run and is safe to re-run: it skips anything that already exists. Prefer it over doing the steps by hand.

### 1. Inspect the source folder

Verify the source exists:

```bash
ls -la "<AREAS>/<Area>"
```

Do not create or delete source Area content unless the user explicitly asks.

### 2. Create Desktop Area structure

Create if missing:

```text
<PROJECTS>/.area-index/<Area>
<DESKTOP>/<Area>/projects -> <PROJECTS>/.area-index/<Area>
```

If source `repositories/` exists, create:

```text
<DESKTOP>/<Area>/repositories -> <AREAS>/<Area>/repositories
```

If an Area still has a legacy `projects/` source folder, treat it as the source repositories folder and report the compatibility fallback. Do not create per-repository symlinks under `<DESKTOP>/<Area>/repositories/`.

If source `notes/` exists, create:

```text
<DESKTOP>/<Area>/notes -> <AREAS>/<Area>/notes
```

If source `docs/` exists, create:

```text
<DESKTOP>/<Area>/docs -> <AREAS>/<Area>/docs
```

Always link with absolute paths. Never overwrite an existing path. If a target exists and points somewhere else, stop and report it.

Project membership is not maintained manually inside `<DESKTOP>/<Area>/projects`. Associate a project with an Area by updating `<PROJECTS>/<Project>/.project.yml` and running `sync-area-projects`.

### 3. Create Area `AGENTS.md`

Create `<DESKTOP>/<Area>/AGENTS.md` if missing. Include:

- Area overview
- repository/worktree layout
- external integration rules
- worker rules

External integration rules should be Area-specific. Defaults:

- If the Area uses Shortcut or another ticket system, say so only in that Area file.
- If the Area uses GitHub Issues, say so only in that Area file.
- If no provider is known, use: no default external provider; ask the user.

Keep the generic rules consistent:

- External descriptions include only Summary, Scope, Acceptance Criteria by default.
- Do not include local filesystem paths or internal implementation task details in external tickets/issues.
- Workers commit completed logical changes with Conventional Commits.
- Workers do not push unless instructed.

Do not overwrite an existing `AGENTS.md`; inspect and edit only if requested.

### 4. Create Area agent launcher

Create:

```text
~/.config/herdr/launchers/<area-slug>-agent.sh
~/.local/bin/<area-slug>-agent
```

Each launcher delegates to the shared `~/.config/herdr/launchers/area-agent.sh`, which must already exist. It should:

- `cd` to `<DESKTOP>/<Area>`
- run `herdr --session <area-slug>` (named session, not the default socket)
- refuse to start inside tmux or inside an existing Herdr pane
- not auto-start any agent harness (Pi, Claude Code, Codex); the human starts one in the pane

Herdr theme is global (`~/.config/herdr/config.toml`). Do not invent per-Area Herdr themes.

Do not overwrite existing scripts or launchers.

### 5. Verify and report

Run:

```bash
bash -n ~/.config/herdr/launchers/<area-slug>-agent.sh
ls -la "<DESKTOP>/<Area>"
ls -la ~/.local/bin/<area-slug>-agent
```

Final response must include:

- Desktop Area path
- created links
- created/kept `AGENTS.md`
- Herdr launcher script and session name
- launcher command
- warnings or skipped paths

### 6. Helper script

`scripts/setup-area.sh`, in this skill's own directory, does steps 2–4:

```bash
<this-skill-dir>/scripts/setup-area.sh \
  --source "$HOME/Documents/2.Areas/<Area>" \
  --external-provider none
```

Supported external providers:

```text
none
shortcut
github-issues
```

Use `--slug <slug>` to override generated command/session names, `--no-launcher` to skip the Herdr launcher, and the environment overrides in the layout table when the roots differ. Run `--help` for the full list.

## Hard Rules

- Do not delete Area files, Desktop folders, repository links, scripts, or launchers.
- Do not overwrite existing `AGENTS.md`, Herdr launchers, leftover tmux scripts, launcher links, or symlinks without approval.
- Do not assume every Area uses the same external ticket/issue provider.
- Keep skills and Area docs provider-agnostic except inside the specific Area `AGENTS.md`.
- Prefer symlinks from Desktop to Documents for stable source content.
- Use ASCII slugs for command/session names.
- Use only portable commands (POSIX/bash 3.2); no GNU-only flags such as `find -printf` or `readlink -f`.
