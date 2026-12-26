# Changelog

This project follows [Semantic Versioning](https://semver.org).

## Unreleased

## 0.2.0 - 2026-12-26

### Changed

- `kickoff` now covers new features and refactors as well as new projects, and reads existing code before asking about it.
- `kickoff` can start by itself when you begin that kind of work. It asks first.
- `kickoff` questions follow from your earlier answers and explain the tradeoffs of important choices, instead of working through a fixed list.
- `kickoff` saves to a new file in `docs/interviews/` each time, instead of `docs/KICKOFF.md`. Existing `docs/KICKOFF.md` files are left alone.
- `kickoff` lists anything you didn't answer as an open question, instead of assuming an answer.
- `kickoff` stops at the requirements and hands over to plan mode, instead of writing milestones.

## 0.1.0 - 2026-12-25

### Added

- `commit` skill, and tips shown after commits made through Claude Code.
- Plugin and marketplace, installable with one command.
- `kickoff` skill for turning an idea into an agreed spec.
