---
name: study-engineering-case
description: Turn one well-known engineering case (such as Netflix chaos engineering, Figma's Postgres sharding or Shopify's modular monolith) into a one-page lesson applied to the user's own system. Use when the user wants to learn from how a company solved a scaling, reliability, API or infrastructure problem, or asks whether that approach suits them. Do not use to design the architecture itself or to review code.
---

# Study an engineering case

## Inputs

- The case, or the user's problem so you can choose one.
- The user's system: scale, team size, stack, current pain. Read the repository if there is one.

## Steps

1. Choose one case. If the user gave a problem, open `references/cases.md` and match on the problem, not on the company's fame.
2. Open the primary source: the company's blog, a paper or a talk by the people who did it. If it cannot be opened, mark it `UNVERIFIED`, use another primary source, or choose another case. Do not fill in from memory.
3. Extract five things, each with the section it came from:
   - problem, with its scale in numbers
   - constraint that ruled out the obvious answer
   - decision, and the options rejected
   - trade-off they accepted
   - result, and who measured it
4. Separate what the source says from what you infer.
5. Compare scale: put their numbers beside the user's. Say plainly if the user is orders of magnitude smaller.
6. Write when it does **not** apply, with at least two concrete conditions. Then decide: applies, applies in part, or does not.
7. Propose one small experiment for the user's system: under a week, reversible, one measure, one stop condition. If the lesson does not apply, the experiment tests the simpler alternative.
8. Add the source link to the notes. Fit everything on one page.

Do not run anything against production.

## Output

One page: **Case and source**, **Problem**, **Constraint**, **Decision**, **Trade-off**, **Result**, **Does not apply when**, **Your system**, **One experiment**.

## Done when

- [ ] The primary source was opened in this session and is linked.
- [ ] Every number about the case appears in the source.
- [ ] At least two conditions where it does not apply.
- [ ] One experiment, with a measure and a stop condition.
- [ ] About 500 words or fewer.
