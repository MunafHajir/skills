# Contributing

## Add a skill

1. Create a branch: `git switch -c feat/my-skill`
2. Copy the template: `mkdir -p skills && cp -r templates/skill skills/my-skill`
3. Write `skills/my-skill/SKILL.md`. The `name` must match the folder name.
4. Add the skill to `README.md`, including its command, `/munafhajir-skills:my-skill`.
5. Add a line under **Unreleased** in `CHANGELOG.md`.
6. Run the checks below, then open a pull request.

A good skill does one job, says clearly when it should be used, and stays short. Claude already knows the basics, so write down only what it wouldn't do by default.

## Try it locally

```bash
claude --plugin-dir .
```

## Run the checks

On Windows, use Git Bash.

```bash
bash tests/check-skills.sh
for test in tests/test-*.sh; do [ -e "$test" ] && bash "$test"; done
claude plugin validate . --strict
claude plugin validate . --profile directory
```

## Commits

Use [Conventional Commits](https://www.conventionalcommits.org), such as `feat(commit): detect vague titles`.

## Release (maintainers)

1. Raise `version` in `.claude-plugin/plugin.json`. Users only receive an update when it changes.
   - New skill: `0.1.0` → `0.2.0`
   - Fix: `0.1.0` → `0.1.1`
2. Move the **Unreleased** entries in `CHANGELOG.md` under the new version and date.
3. Merge to `main`, then run `claude plugin tag --push`.

Never rename the plugin or a published skill without a migration plan, because existing installs and habits depend on those names.
