# LLM Result Consumption Was Confused with LLM Extraction

Reported: 2026-12-27

Status: Open; the scope has been clarified, and corrected research awaits
developer validation.

## Context and Evidence

The developer was considering a common map/struct returned by
`fetch_and_parse/1` and the cost of compatibility across lifecycle sources.
When the developer introduced LLM API use, the assistant interpreted it as
using an LLM to extract and normalize source documents.

The resulting report was titled "LLM-Assisted Lifecycle Extraction and
Normalization" at `docs/research/llm-assisted-lifecycle-extraction-and-normalization.md`.
Its central comparison concerned deterministic extraction, per-call LLM
extraction, hybrid checking, and reviewed preparation workflows. When asked
for a summary, the assistant repeated that framing.

The developer clarified that the LLM receives the function's result; it does
not perform `fetch_and_parse/1`. Later clarifications establish the substantive
question: how much do fine semantic distinctions improve an application's
judgment, including when an LLM is the consumer? The subsequent substitution
of a serialization question is recorded separately in issue 0005 at
`docs/issues/0005-format-comparison-substituted-for-semantic-value.md`.

## Cause and Impact

The assistant changed the LLM's role from downstream consumer to source-data
interpreter without establishing that this served the intended task. It then
compared mechanisms for that assumed role. The written report and repeated
summary establish this mismatch; they do not establish a running integration
defect, because no extraction implementation or inference call was performed.

The developer's underlying question about the value of semantic distinctions
and compatibility work remained unanswered. Mentioning consumption briefly
in the original report did not resolve its different central premise.
The separately requested Elixir library survey was authorized, but its
extraction-oriented framing also required correction.

## Directed Follow-Up and Limits

The developer requested this issue record, reported removing affected documents,
and directed that historical references use plain text rather than broken
links. Rewriting and renaming were subsequently authorized. The supplied
rollback diff establishes the starting contents, including the former report
and the published ReductionBounds issue record.

The replacement research is
`docs/research/application-value-of-lifecycle-semantic-distinctions.md`.
The old extraction-report path is removed. The library survey at
`docs/research/elixir-local-llm-and-api-library-options.md` is rewritten around
supplying results to models rather than assigning extraction to them.
The cross-source report's references and ExDoc registration are updated.

Former document names and the mistaken scope are recorded here as plain text.
Earlier decisions, the prototype, application source, dependencies, and the
published ReductionBounds issue record are not changed by this correction.
No detailed semantic model or library selection is accepted by these edits.

## Resolution Criteria

1. The developer reviews whether the corrected research evaluates application
   decisions and the benefit of additional semantic detail for those decisions.
2. Keep the roles of the library and any model consumer explicit in the reviewed
   scenarios. Record unresolved applications and evidence needs.
3. Record later scope decisions separately when authorized. Generating docs
   verifies integration, not the usefulness of the proposed information.
