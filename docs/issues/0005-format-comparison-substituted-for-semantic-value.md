# Format Comparison Was Substituted for Semantic Value

Reported: 2026-12-27

Status: Open; the corrected question is documented and usage validation remains
pending.

## Context and Evidence

Following issue 0004 at
`docs/issues/0004-confused-llm-consumption-with-extraction.md`, the developer
clarified that an LLM receives the result of `fetch_and_parse/1`. The assistant
then shifted the task to comparing JSON, Markdown, prose, and Elixir expression
syntax, recommending a JSON projection in its progress messages.

The assistant prepared a draft titled "Lifecycle Result Formats for LLM
Consumers" at `docs/research/lifecycle-result-formats-for-llm-consumers.md`.
It was not delivered as a completed corrected research package. The developer
rejected the format framing and explicitly said that representation syntax
was not the concern: the issue was data semantics.

The assistant then focused on preserving detailed meanings such as support
capability and entitlement. The developer further clarified that the question
is how much those fine differences matter as judgment material, or in an
application that uses EOL information. Their existence is not itself a reason
to implement a detailed common model.

## Cause and Consequences

| Assistant assumption | Consequence |
| --- | --- |
| A downstream model-consumer question primarily calls for a serialization comparison. | The work moved to encodings and API envelopes instead of the value of the information supplied. |
| Identifying semantic differences establishes a need to preserve and normalize all of them. | Additional design and maintenance work was justified before connecting the distinctions to application decisions. |
| Better-formed or more detailed input implies better judgment. | The intended decision, acceptable uncertainty, and material benefit remained unspecified. |

These are evidenced by the assistant's proposed comparisons and progress
messages and the developer's corrections. No model experiment establishes
that the suggested encoding or semantic detail improves decisions. The
developer had to correct the framing repeatedly before useful scope analysis
could proceed.

## Directed Follow-Up

The developer requested that this misunderstanding also be recorded in
`docs/issues/`. The replacement research is
`docs/research/application-value-of-lifecycle-semantic-distinctions.md`.
It compares the value of distinctions against candidate application decisions
and the cost of making them available or normalizing them. It treats an LLM
as one possible consumer rather than the source of the application requirements.

The rejected format-comparison draft is not included in the delivery or ExDoc
registration. Historical paths and titles above are plain text, not links to
removed documents. No application API, semantic fields, or serialization
implementation is adopted by the correction.

## Resolution Criteria

1. Review explicit application questions and what outcomes count as useful.
2. Compare minimal facts, facts with source explanations, and detailed common
   semantics. Identify cases where additional detail should and should not
   change an action or justify withholding judgment.
3. Assess decision benefit against implementation, maintenance, interpretation,
   and review costs. Keep unsupported benefit claims and missing evidence visible.
4. Record scope decisions, including deliberate exclusions or deferrals, when
   directed by the developer. Additional fields are options, not default requirements.

Documentation generation checks integration only. This issue remains open
pending developer review of the corrected investigation.
