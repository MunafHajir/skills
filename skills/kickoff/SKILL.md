---
name: kickoff
description: Interviews you about a new project until the requirements are clear, then writes a short spec for approval before any code. Run it when starting something from scratch.
argument-hint: "[your idea in a sentence or two]"
disable-model-invocation: true
---

# Kickoff

Interview the user about what they want to build until you both understand it the same way. Then write it down. **Write no project code until the user approves the spec.**

## 1. Get the idea

If the user hasn't described an idea, ask for it in a sentence or two. Then look at the current folder. If it holds an existing project, read enough to avoid asking what the files already answer.

Look facts up yourself. Ask the user only for decisions and for things only they know.

## 2. Interview in rounds

Cover these areas, skipping any that clearly don't apply:

1. **Problem:** what's wrong today, and why solve it now?
2. **Users:** who are they, and how many?
3. **Core flow:** what does someone do from start to finish?
4. **First version:** what must it do, and what can wait?
5. **Data:** what's stored, where does it come from, and is any of it sensitive?
6. **Accounts and access:** who can see or do what?
7. **Look and platform:** web, mobile, desktop or command line? Any examples they like?
8. **Technology and integrations:** what do they know, already use or need to connect to?
9. **Limits:** deadline, budget, hosting, legal rules.
10. **Success:** how will they know it works?

**Each round:**

- Ask at least 5 questions, or fewer only when fewer decisions remain. Don't pad a round with trivia.
- Ask only what can be answered now. If a question depends on another answer, save it for a later round.
- Give every question a recommended answer with a short reason, worded so that "yes" accepts it.
- Number questions continuously across rounds, so that "Q7" always means one thing.
- Then stop and wait for the answers.

Use this format:

```
**Round 1: the problem and the people**

**Q1. Who will use this first?**
Just you, your team, or the public?
→ Recommended: your team, because you can get feedback quickly.
```

**Between rounds:**

- Say briefly what's now settled, then ask what those answers opened up.
- If an answer is vague, such as "make it fast", ask for an example or a number.
- If two answers conflict, point it out and ask which one wins.
- If the idea is bigger than the time or budget allows, say so and suggest what to cut.
- If the user skips a question, ask it again once. If they skip it again, use your recommendation and record it as an assumption.
- If the user seems unsure, explain the choice in everyday words with an example. Don't assume they know technical terms.

## 3. Know when to stop

Stop when another developer could build the first version without guessing. Stop at once if the user says "enough" or similar. Use your recommendation for anything still open and record it as an assumption.

## 4. Write the spec

Save it to `docs/KICKOFF.md`. If that file exists, ask whether to replace it or use another name. Never overwrite another spec, such as `SPEC.md`.

Keep it short enough to read in about five minutes, and use the user's own words where possible:

```markdown
# <Project name>

## Problem
## Users
## How it works
## First version
Each feature, with a way to check that it works.
## Not included
What was left out or postponed, and why.
## Data and access
## Technology
Each choice, with its reason.
## Milestones
Small steps, each ending in something the user can try.
## Success
## Assumptions
Everything the user didn't confirm. Write "None" if there aren't any.
```

## 5. Get approval

Give a five-line summary, list the assumptions, and ask whether the spec matches what they want. If not, update the file and ask again.

Once they approve, offer to start the first milestone. Don't start until they say yes.
