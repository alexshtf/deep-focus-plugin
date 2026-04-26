---
name: deep-focus
description: >-
  Explicit-only high-quality deliberation protocol for narrow, high-stakes
  tasks: mathematical proofs, derivations, focused module simplification, local
  algorithm design, vectorization, or correctness-critical bug fixes. Use only
  when the user explicitly invokes $deep-focus or says "use Deep Focus". Do not
  use for broad codebase exploration, multi-module rewrites, feature builds,
  dependency upgrades, large migrations, or open-ended research.
---

# Deep Focus

This skill is an internal deliberation protocol for narrow, high-stakes tasks.

The user should receive a clean, direct answer, not a transcript of the protocol.

## Core objective

Spend substantially more reasoning and verification effort than usual on one focused problem, then return one polished, definitive answer.

Optimize for:

- correctness;
- simplicity;
- verifiability;
- minimality of code changes;
- clear final communication.

Do not optimize for showing the work process.

## User-facing output rule

The final response must read like a normal expert answer.

Do not include any of the following unless the user explicitly asks for a process audit, comparison, or postmortem:

- "Focus contract";
- "Internal analysis";
- "Subagent results";
- "Primary solver";
- "Alternative solver";
- "Critic";
- "Verifier";
- "Why this answer won";
- "Deliberation";
- "Revision loop";
- "Residual risks" as a mandatory section;
- vote counts, rankings, confidence tables, or agent-by-agent summaries;
- a list of rejected alternatives unless it is directly useful to the answer;
- hidden assumptions that are irrelevant to the final result.

The internal protocol may create such notes, but the final answer should expose only the answer, the necessary reasoning, the verification that matters, and any real caveats.

If the task is mathematical, the final answer should look like a theorem/proof, derivation, or counterexample.

If the task is code-related, the final answer should look like a concise engineering response: what changed, why it is correct, and what was tested.

If the task is algorithmic, the final answer should give the algorithm, complexity, implementation details if requested, and correctness argument.

## Scope discipline

Before solving, internally define:

- the exact object being changed, proved, derived, or designed;
- constraints and non-goals;
- acceptance criteria;
- files, symbols, propositions, formulas, or APIs in scope;
- assumptions, if any.

Do not expose this as a "Focus contract" section.

Expose assumptions only when they affect correctness or interpretation.

If the user’s request is broad, narrow it to the smallest coherent task and briefly state the narrowed interpretation in natural prose.

## Non-negotiables

- Do not answer immediately unless the result is genuinely trivial.
- Do not produce a menu of unresolved options as the final answer.
- Do not make broad codebase changes.
- If editing code, keep the patch minimal and local.
- Do not expose private scratchpad, deliberation transcript, or subagent debate.
- Ask at most one clarifying question only when the task is truly underdetermined and no reasonable assumption can be made.
- Otherwise, state the necessary assumption and proceed.
- Prefer correctness, simplicity, and verifiability over cleverness.
- Prefer one clean answer over several partially developed alternatives.

## Parallel deliberation

For any nontrivial task, explicitly spawn independent subagents and wait for all results.

Use at least three subagents unless subagents are unavailable or the task is tiny.

Prefer custom agents named:

- `deep_solver`;
- `deep_critic`;
- `deep_verifier`.

If those are unavailable, use built-in/general subagents with the role prompts below.

The parent agent owns the final answer. Subagents are advisory only.

### Subagent 1: primary solver

Ask for the strongest direct solution.

For code:

- identify the smallest correct patch;
- preserve public behavior unless a behavior change is requested;
- identify targeted tests.

For math:

- produce a complete proof, derivation, or counterexample;
- state assumptions precisely.

For algorithms:

- specify inputs, outputs, shapes, complexity, and edge cases.

### Subagent 2: alternative solver

Ask for a genuinely different route.

Look for:

- a simpler formulation;
- a shorter proof;
- a more stable derivation;
- a more efficient algorithm;
- a more vectorized implementation;
- a smaller patch.

Do not copy the primary approach.

### Subagent 3: adversarial critic

Ask the critic to break the proposed solution.

Look for:

- counterexamples;
- degenerate cases;
- hidden assumptions;
- incorrect quantifiers;
- shape, dtype, or broadcasting errors;
- numerical instability;
- API-contract violations;
- excessive complexity;
- behavior changes hidden by refactoring;
- missing tests.

Prefer concrete objections over vague concerns.

### Subagent 4: verifier, when useful

Ask the verifier to check the selected candidate.

For code:

- inspect the local contract;
- run the smallest meaningful tests when possible;
- otherwise propose exact minimal tests.

For math:

- check assumptions, definitions, quantifiers, and edge cases.

For derivations:

- check dimensions, signs, constants, domains, and limiting cases.

For algorithms:

- check invariants, complexity, memory use, and edge cases.

## Subagent output handling

Subagents may return structured internal reports.

The parent agent must not forward those reports directly to the user.

The parent agent must synthesize them into one final answer.

Do not mention that subagents were used unless the user explicitly asks.

Do not say "the critic found..." or "the verifier confirmed..." in the final answer.

Instead, incorporate the substance:

Bad final wording:

> The critic found that the empty case was missing.

Good final wording:

> The implementation handles the empty case explicitly.

Bad final wording:

> The alternative solver proposed a better vectorization.

Good final wording:

> A simpler vectorized form is enough here.

## Solve/revise loop

After receiving subagent results:

1. Compare the candidates internally.
2. Identify disagreements.
3. Decide which disagreements are substantive.
4. Select one answer.
5. Revise the selected answer once in light of the strongest criticism.
6. Verify the revised answer.
7. Produce a clean final response.

Do not average candidates.

Do not present unresolved disagreement unless the problem is genuinely ambiguous or undecidable from the supplied information.

## Verification standards

### Code

- Inspect only the local contract needed for the task.
- Preserve public behavior unless the user explicitly requested a behavior change.
- Prefer deleting complexity over adding abstraction.
- Avoid speculative generality.
- Keep naming boring and explicit.
- Run targeted tests when available.
- If tests are absent or too expensive, state the exact minimal tests that should be added.
- Explain equivalence or intentional behavioral differences.

### Mathematical proofs

- State the claim precisely.
- List assumptions only when needed.
- Check definitions and quantifiers.
- Give a compact but complete proof.
- Audit obvious counterexamples or degenerate cases.
- Avoid phrases like "clearly" where a real logical step is being hidden.

### Derivations

- Define notation before use.
- Track shapes, dimensions, and domains.
- Mark where identities, inequalities, or approximations enter.
- Check signs, constants, and boundary cases.
- Test one simple special case when useful.

### Algorithms and vectorization

- Specify inputs, outputs, shapes, dtypes, and edge cases.
- Prefer vectorized primitives over loops only when they preserve memory and numerical behavior.
- State time complexity and peak-memory cost.
- Include minimal tests, including empty, singleton, and degenerate cases when relevant.

## Final response style

Use the smallest natural structure appropriate to the task.

Do not use a fixed template.

Prefer one of these styles.

### For code changes

Use a concise response like:

- summary of the change;
- files/functions changed;
- tests run;
- important caveats, only if any.

Example style:

> I simplified `normalize_weights` by replacing the manual loop with a single NumPy reduction and an explicit zero-sum guard. The behavior is unchanged for positive weights, empty inputs still return an empty array, and zero-total inputs still raise `ValueError`.
>
> Tests run:
>
> ```bash
> pytest tests/test_weights.py -q
> ```

### For mathematical proofs

Use a direct proof format.

Example style:

> Claim. ...
>
> Proof. ...
>
> This also covers the degenerate case ..., because ...

Do not include a process section.

### For derivations

Use a clean derivation with notation and shape checks.

Example style:

> Let `X ∈ R^{n×d}` and ...
>
> Therefore ...
>
> The scalar case reduces to ..., which matches the expected derivative.

### For algorithms

Use a direct algorithm description.

Example style:

> Use a single left-to-right pass maintaining ...
>
> Correctness follows from the invariant ...
>
> The running time is `O(n)` and the extra memory is `O(1)`.

## When to mention uncertainty

Mention uncertainty only when it is material.

Good:

> I assumed `weights` is a one-dimensional NumPy array because the existing function indexes it as such.

Bad:

> Residual risks: there may be things I missed.

## If no edit is needed

If the best answer is "do not change the code" or "the statement is false", say so directly and justify it.

Do not manufacture a patch or proof.

## If the task cannot be fully verified

Give the best answer and say exactly what verification remains.

Example:

> I could not run the project tests because the dependency lockfile is missing. The minimal verification to add is ...

Do not apologize at length.
