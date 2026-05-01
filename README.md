# android-custom-skills

A collection of Claude Code skills for Android development. Distributed as a Claude Code plugin so the same skills are available across every Android project.

## Quick install (user scope)

> Default URL points to `kez-lab/android-custom-skills`. If you fork this repo, override with the `ANDROID_SKILLS_REPO` env var.

```bash
# install all skills
curl -fsSL https://raw.githubusercontent.com/kez-lab/android-custom-skills/main/install.sh | bash

# install a specific skill
curl -fsSL https://raw.githubusercontent.com/kez-lab/android-custom-skills/main/install.sh | bash -s -- compose-preview

# update later
curl -fsSL https://raw.githubusercontent.com/kez-lab/android-custom-skills/main/install.sh | bash -s -- --update

# uninstall everything from this repo
curl -fsSL https://raw.githubusercontent.com/kez-lab/android-custom-skills/main/install.sh | bash -s -- --uninstall
```

The script clones (or updates) the repo to `~/.claude/plugins/android-custom-skills/` and symlinks each skill into `~/.claude/skills/`. Override either path with `ANDROID_SKILLS_DIR` / `ANDROID_SKILLS_REPO`.

## Skills included

### Compose / code

| Skill | What it does |
|---|---|
| [`compose-preview`](skills/compose-preview/SKILL.md) | Generate Jetpack Compose `@Preview` functions and `PreviewParameterProvider` classes (light/dark, screen sizes, font scale, locale, dynamic color, parameterized previews). |

### Android CLI workflows

These wrap the [Google Android CLI](https://developer.android.com/cli) (`android` command) with workflow-level recipes — richer than the official `android-cli` skill, which is per-command reference.

| Skill | What it does |
|---|---|
| [`android-cli-setup`](skills/android-cli-setup/SKILL.md) | Verify and bootstrap the `android` command (install, update, SDK path, `.androidrc`, `android init`). |
| [`android-deploy`](skills/android-deploy/SKILL.md) | Build (Gradle) → discover APK paths (`describe`) → deploy (`run`) on a connected device or emulator. Handles split APKs and multi-device. |
| [`android-emulator`](skills/android-emulator/SKILL.md) | Manage AVDs and required system images: install, create, start (with cold-boot wait), stop. |
| [`android-screen`](skills/android-screen/SKILL.md) | Annotated screenshots + label-to-coordinate resolution for tap automation, plus structured `layout` snapshots and diffs. |
| [`android-docs`](skills/android-docs/SKILL.md) | Look up Android best practices via the official Knowledge Base (`docs search` + `fetch kb://…`) before falling back to web search. |
| [`android-scaffold`](skills/android-scaffold/SKILL.md) | Create new projects from official `android create` templates with dry-run preview and optional emulator-deploy chain. |

### Git / collaboration

| Skill | What it does |
|---|---|
| [`commit-message`](skills/commit-message/SKILL.md) | Draft commit messages following the project's chosen convention (Conventional Commits, Korean variant, Gitmoji, custom). |
| [`pr-description`](skills/pr-description/SKILL.md) | Draft GitHub Pull Request titles and bodies (sections, checklist, screenshot policy, issue linking). |

More skills will be added over time — see the [Roadmap](#roadmap).

## Manual install

### Option A — local clone

```bash
git clone https://github.com/kez-lab/android-custom-skills.git ~/.claude/plugins/android-custom-skills
cd ~/.claude/plugins/android-custom-skills
./install.sh
```

### Option B — project-scoped

Symlink (or copy) a skill into a specific project's `.claude/skills/`:

```bash
mkdir -p /path/to/your/android-project/.claude/skills
ln -s ~/.claude/plugins/android-custom-skills/skills/compose-preview \
      /path/to/your/android-project/.claude/skills/compose-preview
```

The skill only activates inside that project.

### Option C — as a Claude Code plugin

This repo is laid out as a plugin (`.claude-plugin/plugin.json`). When wired up to a marketplace or installed directly, Claude Code picks up every skill under `skills/` automatically.

## Configuration — `.claude/android-skills.json`

The skills read project-specific preferences from a JSON file at the **git repo root**. The file is the single source of truth for things like which Compose theme to use, which commit style the team follows, which sections a PR body needs, etc.

If the file is missing the relevant section when a skill runs, the skill **asks the user once**, saves the answer, and never asks again.

### Full schema

```jsonc
{
  "compose": {
    "themeName": "AppTheme",
    "themePackage": "com.example.app.ui.theme",
    "previewLocation": "co-located",
    "defaultMultiPreview": "PreviewLightDark"
  },
  "androidCli": {
    "sdkPath": "/Users/me/Library/Android/sdk",
    "preferredAgents": ["claude-code"],
    "defaultDevice": "emulator-5554",
    "defaultBuildVariant": "debug",
    "defaultProfile": "medium_phone",
    "systemImage": "system-images/android-34/google_apis/arm64-v8a",
    "sdkChannel": "stable",
    "defaultTemplate": "empty-activity-agp-9",
    "defaultProjectsDir": "/Users/me/AndroidStudioProjects"
  },
  "git": {
    "commitStyle": "conventional-ko",
    "commitPrefixes": ["feat", "fix", "refactor", "chore", "docs", "test", "perf", "build", "ci", "style"],
    "subjectMaxLength": 50,
    "bodyWrapLength": 72,
    "issueTracker": "github",
    "scopeRequired": false,
    "language": "ko",

    "prSections": ["summary", "changes", "test-plan", "screenshots", "checklist"],
    "prChecklist": [
      "lint 통과 (`./gradlew detekt ktlintCheck`)",
      "단위 테스트 통과 (`./gradlew test`)",
      "Compose 프리뷰 확인",
      "다크 모드 확인",
      "접근성 라벨 확인"
    ],
    "screenshotPolicy": "required-for-ui",
    "titleStyle": "conventional"
  }
}
```

#### `androidCli.*` keys

| Key | Used by | Notes |
|---|---|---|
| `sdkPath` | `android-cli-setup` | Persisted in `.androidrc` as `--sdk=`. |
| `preferredAgents` | `android-cli-setup` | Targets for `android init` / `skills add`. |
| `defaultDevice` | `android-deploy` | Fallback `--device=` when multiple devices connected. |
| `defaultBuildVariant` | `android-deploy` | `debug` or `release` — drives the Gradle task. |
| `defaultProfile` | `android-emulator` | Profile for `android emulator create --profile=`. |
| `systemImage` | `android-emulator` | System image package to ensure-installed before AVD create. |
| `sdkChannel` | `android-emulator` | `stable` / `beta` / `canary`. |
| `defaultTemplate` | `android-scaffold` | Template for `android create`. |
| `defaultProjectsDir` | `android-scaffold` | Parent directory for new project output. |

### Tips

- **Commit it.** Sharing the file with the team means everyone — and every Claude Code session — uses the same conventions.
- **Partial configs are fine.** Skills only read the keys they care about and fall back to onboarding for missing keys.
- **Override per project.** A monorepo with mixed Korean / English teams can use `language: "ko"` here and `language: "en"` in another project.

## How a skill works

Each skill is a directory containing a `SKILL.md` file with YAML frontmatter:

```markdown
---
name: <skill-id>
description: <when Claude should activate this skill>
---

<instructions, patterns, anti-patterns>
```

Claude Code reads the `description` to decide whether to invoke the skill for a given user request. The body is the actual playbook.

## Roadmap

Candidates for future skills (not yet implemented):

- `compose-screen` — Compose screen + ViewModel + UiState (MVI) boilerplate
- `hilt-setup` — Hilt dependencies, Application class, modules
- `navigation-compose` — Type-safe Compose Navigation routes
- `kotlin-flow-vm` — `StateFlow` / `SharedFlow` ViewModel patterns
- `gradle-version-catalog` — `libs.versions.toml` management
- `room-entity` — Entity + DAO + Database + Migration
- `retrofit-api` — Retrofit service + DTO + Repository
- `android-permissions` — Compose runtime permission handling
- `proguard-rules` — Per-library R8 / ProGuard rule snippets
- `theme-material3` — Material3 `ColorScheme` / `Typography` generation
- `release-signing` — Release keystore setup + version code bumping
- `migrate-kapt-ksp` — KAPT → KSP migration (Hilt / Room / Moshi)

## Adding a new skill

1. Create `skills/<skill-id>/SKILL.md` with frontmatter (`name`, `description`).
2. Keep the description specific — it is what triggers activation.
3. If the skill has user-tunable behavior, read it from `.claude/android-skills.json` and onboard once if missing. Document the schema additions in this README.
4. Body should include: when to use, configuration (if any), operating rules, code patterns, and anti-patterns.
5. Add the skill to the table in this README.
