---
name: commit
description: Creates clean, well-described git commits and splits mixed changes into separate ones. Use whenever the user asks to commit, save or check in their changes, or asks for a commit message.
argument-hint: "[what to commit, or extra context]"
---

# Commit

Turn the current changes into commits that a teammate could understand, review and undo one at a time.

If the user asks only for a commit message, write the message and don't commit.

## 1. Look before committing

Run `git status`, `git diff HEAD` and `git log -15 --format=%s`. Read untracked files that would be included. In a repository with no commits yet, use `git status` and read the files instead.

- **Nothing to commit:** say so and stop.
- **Some files already staged:** the user chose them on purpose. Commit only what's staged, and mention what's left out.
- **Merge, rebase or conflict in progress:** explain it and ask how to proceed.

## 2. Check for problems

- **Secrets:** never commit `.env` files, private keys, tokens or passwords, including ones inside ordinary files. Leave them out, tell the user, and suggest `.gitignore`.
- **Leftovers:** point out debug output, commented-out code, build output and unrelated edits.
- **Branch:** on `main` or `master`, unless this is the first commit, offer a branch such as `feat/short-name`. If the user already chose to commit there, or the project clearly works that way, go ahead.

## 3. Decide on one commit or several

A commit has one purpose. If the title needs "and", it's probably two commits. Keep a change together with its own tests and docs. Every commit should leave the project working.

**One purpose:** commit without asking.

**Several purposes:** show the split and wait for approval:

```
I'd split this into 2 commits:
1. fix(login): reject expired tokens (auth.js, auth.test.js)
2. docs: explain token settings (README.md)
```

If one file contains changes for several commits, stage only the relevant parts by building a patch and running `git apply --cached`. Don't use interactive commands such as `git add -p`.

## 4. Write the message

Use the repository's own style if its history clearly has one. Otherwise use [Conventional Commits](https://www.conventionalcommits.org):

```
type(scope): what this commit does

Why the change was needed, and anything a reviewer can't see in the code.

Closes #123
```

- **Types:** `feat`, `fix`, `docs`, `refactor`, `perf`, `test`, `build`, `ci`, `style`, `chore`, `revert`
- **Scope:** optional; the part of the project affected.
- **Title:** written as a command ("add", not "added"), with no full stop. Aim for 50 characters; never go over 72.
- **Description:** explain *why*, wrapped at 72 characters. Skip it when the title says everything.
- **Breaking change:** add `!` after the type and a `BREAKING CHANGE:` line saying what users must do.
- **Issue numbers:** include only ones the user, branch name or code mentions. Never invent one.

| Avoid | Prefer |
|---|---|
| `fix bug` | `fix(cart): stop double charge on retry` |
| `updates` | `refactor(api): move validation into middleware` |
| `feat: add login and fix header` | two commits |

## 5. Commit

Stage files by name, not with `git add .` or `git add -A`, so nothing slips in. Keep any trailers the user's settings require, such as `Co-Authored-By`.

- **A hook fails:** fix the cause if it's within these changes, then commit again. Never bypass it with `--no-verify`.
- **Never push**, and never amend or rewrite existing commits, unless the user asks.

## 6. Report back

List each commit's short hash and title. Add one tip only if something could be better next time, such as committing sooner. If nothing could, stop there.
