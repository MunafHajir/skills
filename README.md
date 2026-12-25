# Munaf Hajir's Skills for Claude Code

[![CI](https://github.com/MunafHajir/skills/actions/workflows/ci.yml/badge.svg)](https://github.com/MunafHajir/skills/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Small, focused skills that build good development habits into [Claude Code](https://code.claude.com/docs). Install them once and use them in every project.

## Install

Run this in your terminal:

```bash
claude plugin install munafhajir-skills --marketplace MunafHajir/skills
```

Then start a new Claude Code session and type `/munafhajir-skills:` to see the skills.

<details>
<summary>Using Claude Code older than 2.1.292?</summary>

Run these inside Claude Code:

```
/plugin marketplace add MunafHajir/skills
/plugin install munafhajir-skills@munafhajir
```

</details>

<details>
<summary>Want to copy a single skill instead?</summary>

Copy its folder from [`skills/`](skills) into `~/.claude/skills/`. You won't get updates or hooks this way, and the command loses its prefix, so `/munafhajir-skills:name` becomes `/name`.

</details>

## Skills

### Git

Skills for a history that's easy to read, review and revert.

#### `/munafhajir-skills:commit`

Creates clean commits from your current changes. Type the command, or just ask Claude to "commit this".

- Writes clear titles and explains why the change was made
- Uses [Conventional Commits](https://www.conventionalcommits.org), or your repository's own style if it has one
- Suggests a split when changes serve several purposes, and waits for your approval
- Leaves out secrets, and never pushes unless you ask

**Commit tips.** After any commit made through Claude Code, even without this skill, a small hook checks it and shows up to two tips:

```
Commit tips for a1b2c3d:
  - Large commit (14 files, 620 lines). Smaller commits, one per purpose, are easier to review and undo.
```

It looks for large commits, vague or badly formatted titles, commits made directly to `main`, and files likely to contain secrets. Good commits get no message. The hook runs on your computer, never blocks a commit and sends nothing anywhere. On Windows it needs [Git for Windows](https://git-scm.com/downloads/win).

<details>
<summary>Change the limits or turn tips off</summary>

Add any of these to `env` in `~/.claude/settings.json`:

```json
{
  "env": {
    "MUNAFHAJIR_COMMIT_NOTICE": "off"
  }
}
```

| Variable | Default | What it does |
|---|---|---|
| `MUNAFHAJIR_COMMIT_NOTICE` | `on` | `off` turns tips off |
| `MUNAFHAJIR_COMMIT_MAX_FILES` | `10` | Most files before a commit is called large |
| `MUNAFHAJIR_COMMIT_MAX_LINES` | `400` | Most changed lines, not counting lockfiles |
| `MUNAFHAJIR_COMMIT_MAX_TITLE` | `72` | Longest title, in characters |
| `MUNAFHAJIR_COMMIT_FORMAT` | `auto` | `auto` follows the repository, `conventional` always checks, `any` never checks |
| `MUNAFHAJIR_COMMIT_PROTECTED` | `main master` | Branches to warn about; `none` turns this off |

</details>

### Planning

Skills for getting the idea right before writing code.

#### `/munafhajir-skills:kickoff`

Starting something from scratch? This skill interviews you until the requirements are clear, so Claude doesn't build the wrong thing.

```
/munafhajir-skills:kickoff an app that helps my gym track memberships
```

- Asks plain-language questions in rounds, each with a recommended answer you can accept with "yes"
- Points out vague answers, conflicts and plans too big for the time available
- Saves the result to `docs/KICKOFF.md`, including anything it had to assume
- Writes no code until you approve the plan

It runs only when you type it, so it never interrupts other work. Say "enough" to end the interview early.

## Update or remove

```bash
claude plugin update munafhajir-skills@munafhajir
claude plugin uninstall munafhajir-skills@munafhajir
```

To update automatically, open `/plugin` in Claude Code, go to **Marketplaces**, select `munafhajir` and enable auto-update.

## Contributing

Ideas, fixes and new skills are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md), and [CHANGELOG.md](CHANGELOG.md) for what's changed.

## License

[MIT](LICENSE)
