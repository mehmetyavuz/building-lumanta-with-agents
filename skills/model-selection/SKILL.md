---
name: model-selection
description: Use in any software project whenever work is handed to a subagent, a new session, or Workflow agents (Agent tool model, start_session model, agent() opts), and when a task moves between phases. Picks the model by the kind and difficulty of the work - Fable for visual design and planning, Opus for complex work, cheaper models (Sonnet, Haiku) as tasks get easier; effort medium on Fable, high on the others unless told otherwise.
---

# Model selection

Goal: keep quality where the work needs it, and don't spend tokens on easy work.

## Rule

| Work | Model | Examples |
|---|---|---|
| Visual design and planning | `fable` | UI/UX design, mockups, design systems, screen flows, implementation plans, architecture drafts, specs |
| Complex work | `opus` | Changes across many files, hard debugging, concurrency, performance, security, code with unclear requirements, algorithms |
| Well-defined, medium difficulty | `sonnet` | Building a feature with a clear plan, adding tests, contained refactors, code review |
| Easy, mechanical work | `haiku` | Searching and reading code, summarising files, renaming, formatting, one-line fixes, simple checks |

**Effort:** unless told otherwise, use `medium` on Fable and `high` on the other models.

**Move to a cheaper model as the work gets easier.** A typical flow: Fable produces the plan or design, Opus writes the hard parts, Sonnet writes the parts with a clear plan, Haiku does mechanical work and checks. Give work to a higher tier only when it really needs it.

**Move up when needed.** If a cheaper model fails twice on the same work, or the result is poor, hand it to the next tier and say why in one line.

## How to apply it

- **Subagents:** choose `model` from the table and set `effort` to the default above. This skill explicitly asks for both, so choosing a model more expensive than your own is allowed. When splitting work, give each part a model that matches its own difficulty. Do not give every part the same model.
- **New sessions:** use the same table for `model`, and the same default for effort if the field exists.
- **Workflows:** set model and effort on each `agent()` call to match that step.
- **Main session:** do not change your own model without asking the user. When the work clearly moves to another tier, suggest it in one line or hand that part to a subagent on the right model.
- The model the user names for a task, and any model or effort rules in the project's CLAUDE.md or memory, come before this table.
