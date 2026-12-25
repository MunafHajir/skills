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
