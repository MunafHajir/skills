---
name: kickoff
description: Interviews the user to settle requirements and tradeoffs before planning, then saves the decisions to a file. Use when the user wants to start a new project, add a feature, or refactor existing code. Not for bug fixes, small edits, questions, or work whose plan is already agreed.
argument-hint: "[what you want to build or change]"
---

# Kickoff

Interview the user until every decision that shapes the work is theirs, then record it for planning. Settle **what** and **why**. Leave **how** and **in what order** (file changes, tasks, milestones) to the plan.

The interview file is the only file this skill writes.

**If you started this skill yourself** and the user didn't ask for it, first ask in one line whether they want a short interview before the work begins. If they decline, carry on with their request without it. If they typed the command, start right away.

## 1. Prepare

If there's no idea yet, ask for it in a sentence or two. Then identify the kind of work, which sets the focus:

- **From scratch:** the problem, who has it, and the smallest version worth using.
- **Feature:** how it fits what already exists, and what must not break.
- **Refactor:** why now, which behavior must stay the same, how to prove it did, and where to stop.

In an existing project, read the code and docs the work touches before the first question. **Facts are yours to find; decisions are the user's to make.** Ask for a fact only when the project can't tell you, such as a deadline or how many people use it.

## 2. Interview

Treat the work as a **decision tree**: each answer settles some decisions and opens others. Work through it in rounds.

**Each round:**

1. Say briefly what the last answers settled.
2. Ask every question that can be answered now, however few. Hold back any question that depends on one still open.
3. Stop and wait for the answers.

Number questions continuously across rounds, so that "Q7" always means one thing. Word each one so that "yes" accepts your recommendation.

**Big decisions** are hard to reverse, change the scope, or have more than one sensible answer. Show the tradeoff, so the user understands what they're choosing:

```
**Q3. Should members sign in with a password or an emailed link?**
Why it matters: changing this later means moving every member's account.
- **Password:** familiar and quick, but you must handle resets and leaks.
- **Emailed link:** nothing to remember or steal, but sign-in fails if the email is slow.
→ Recommended: emailed link, because your members sign in only about once a month.
```

**Small decisions** take one or two lines: the question and your recommendation.

Use everyday words, and explain any technical term the choice depends on.

**Handling answers:**

- **Vague**, such as "make it fast": ask for a number or an example.
- **Conflicting**, with another answer or with the code: show the conflict and ask which wins.
- **Too big** for the time or budget: say so and suggest what to cut.
- **"You decide":** take your recommendation and record it as decided by Claude.
- **Skipped:** ask once more, then record it as an open question. Silence is never agreement.

**Before finishing, check for gaps:** problem, users, main flow, scope, data and privacy, access, platform, integrations, limits such as deadline and budget, and how success is measured. Ask about any that matter here and haven't come up.

The interview is finished when someone who never saw this conversation could plan the work without guessing. It also ends as soon as the user says "enough" or similar: everything unsettled becomes an open question.

## 3. Save the interview

Write one new file, `docs/interviews/YYYY-MM-DD-HHMM-<topic>.md`, using the local time from the system clock and a topic of two to four words, such as `2026-12-26-1430-gym-memberships.md`. Leave earlier interviews as they are, and leave the new file uncommitted.

If plan mode is on, files can't be saved. Ask the user to leave it first.

```markdown
# <Topic>

<Date and time> · <From scratch, Feature or Refactor>

## Goal
The problem, who it's for, and why now.
## Current state
How the relevant code behaves today, with file paths.
## Requirements
Each one with a way to check it.
## Out of scope
What was left out or postponed, and why.
## Constraints
Deadlines, budget, required technology, rules, and behavior that must not change.
## Decisions
Each one with the choice, the reason, the options rejected and why, and who decided: the user or Claude.
## Open questions
Each one with your recommendation. Planning must settle these first.
```

Record conclusions, not the conversation. Every decision in the file must trace back to an answer. If writing it reveals a gap, however small, add it to **Open questions** with your recommendation. "Decided by Claude" is only for choices the user handed over with "you decide".

The file must make sense on its own, because planning may happen in a new session. Leave out sections with nothing in them, except **Open questions**, which then says "None".

Describe sensitive things without copying them: write "uses a Stripe key", never the key, and "stores member emails", never a real one.

## 4. Confirm and hand over

Give the file path, a summary of about five lines, anything the user left to Claude, and any open questions. Ask whether it matches what they want. If not, update the file and ask again.

Once they confirm, offer to plan the work in plan mode using this file, and wait for a yes.
