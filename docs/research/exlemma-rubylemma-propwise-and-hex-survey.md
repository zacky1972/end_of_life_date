# ExLemma Thought Experiment: RubyLemma, PropWise, and the Development Workflow

Date: 2026-12-29.

Status: Documentary research and design options for developer review. ExLemma
is a hypothetical tool name. No tool adoption, new project, API, implementation,
or proof result is established by this report.

## Purpose and Existing Direction

Investigate whether a RubyLemma-like tool could support EndOfLifeDate's public
development process: progressively formalize a concept, generate documentation
and usage examples, validate their fit to the intended purpose, generate code,
and verify the implementation through complementary methods.

The primary question concerns that workflow. Possible improvements to MissingSig
and SpecBound are a second, complementary subject; they do not replace it.
The developer also proposed the reverse direction: derive reviewable test cases
from AI-generated Lean descriptions. Both directions belong in this investigation.

The existing [scenario decision](../decision/0002-refine-specifications-through-usage-scenarios.md)
already connects specifications, examples, and developer validation. Preserve the
[MapSet decision](../decision/0013-adopt-mapset-for-product-id-discovery.md) and
[CI-focused semantic scope](../decision/0015-limit-semantic-normalization-to-ci-coverage.md).
The new question is how tools could make this review more informative.

## Evidence and Search Method

Checked on 2026-12-29 using Hex.pm's public package API, package documentation,
the RubyLemma introduction, and pinned repository documentation. Single-term
searches included `specification`, `property`, `invariant`, `theorem`, `proof`,
`inference`, `synthesis`, `mining`, `formal`, `symbolic`, and `lemma`. The
`specification` search was followed beyond its first page. Relevant results
were reviewed by function rather than by name alone. [H0]

Exact package requests for `exlemma` and `ex_lemma` both returned HTTP 404.
This records registration status, not reservation of either name or evidence
that every Elixir module using a similar name has been checked.

Within this search, no package was confirmed to provide the complete combination
of existing-example extraction, competing specification candidates, Lean-checked
example entailment, distinguishing cases, and developer approval. This is a
limited search result, not a claim of novelty or ecosystem-wide absence.

The published PropWise 0.5.0 archive was read without installing or executing it.
Selected source files and its README were inspected. Its repository README was
also reviewed at commit `8fb29593758cb5d24499687a25692ec69dee0ce1`; these are
separate artifacts, not an assertion that the release equals that checkout.
RubyLemma's README was reviewed at commit
`415f583d81b16fcb8185e1ba1e2969c956b95342`. No RubyLemma or PropWise workflow
was run against EndOfLifeDate. [P1, P2, R2]

## Hex.pm Tools with Related Responsibilities

Descriptions below are documented capabilities, not independently reproduced
results or recommendations to add dependencies.

| Tool | Relevant documented role | Relationship to the thought experiment |
| --- | --- | --- |
| [PropWise](https://hex.pm/packages/propwise) | Analyze implementation ASTs, rank property-testing candidates, and suggest properties and test code. | Closest candidate for suggesting what to test; its starting point is implementation code. [P1, P2] |
| [AB](https://hex.pm/packages/ab) | Generate tests from typespecs and compare two implementations using generated inputs. | Useful for exploring differences once executable candidates exist; sampled comparison is not general equivalence proof. [H1] |
| [StreamData](https://hex.pm/packages/stream_data) / [PropCheck](https://hex.pm/packages/propcheck) | Execute developer-described properties over generated data; PropCheck wraps PropEr. | Potential execution facilities for reviewed properties. Their documented core workflow does not recover intended requirements from examples. [H2, H3] |
| [Lynx](https://hex.pm/packages/lynx) | Verify Erlang/Elixir properties through Lean. | Relevant to later verification of supported code; the listed role is not automatic recovery of intended domain properties. [H4] |
| [Theoria](https://hex.pm/packages/theoria) | Provide an experimental Elixir-native proof/specification kernel. | A different proof infrastructure; not a documented example-to-business-specification workflow. [H5] |
| [TLX](https://hex.pm/packages/tlx) | Supply a TLA+/PlusCal DSL, model checking, and AI-assisted specification workflows. | A related formal-design workflow, with a different specification language and analysis approach. [H6] |
| [ExUnit OpenAPI](https://hex.pm/packages/exunit_openapi) | Generate OpenAPI specifications from controller tests. | Demonstrates a domain-specific test-to-specification direction; OpenAPI extraction is not general behavioral generalization or Lean proof. [H7] |

For the reverse direction, TypeCheck documents generators and spectests from
its type/specification declarations. This is useful prior art for generating
test inputs and checks, but is not an arbitrary Lean proposition-to-Elixir-test
translator. AB is similarly relevant at the typespec boundary. [H1, H8]

## RubyLemma: Examples, Candidates, and Developer Judgment

The introduction describes using existing example tests to propose generalized
rules, checking that candidates account for the examples, and finding inputs
on which candidates disagree. The developer then resolves the intended rule.
For appropriate formalizations, Lean checks entailment of the original examples
and properties of the candidate. Several candidates can satisfy the same examples;
that evidence does not identify the intended requirement. [R1]

The repository distinguishes candidate specifications, formal proofs, runtime
replay, ambiguity, and unknowns. It also distinguishes formal-model conclusions
from their connection to a real implementation. Its offline demonstration is
explicitly described as replaying saved candidates, not performing live AI
inference. The README presents a research preview, so advertised examples must
not be treated as unrestricted Ruby or Elixir coverage. [R2]

For EndOfLifeDate, the transferable idea is to expose competing interpretations
and concrete review questions before code generation. Direct reuse of the Ruby
frontend would require a separate compatibility and cost investigation.

## PropWise: Property Suggestions from Implementation Structure

PropWise documents pattern and inverse-pair detection, purity classifications,
ranking, and generated StreamData/PropEr suggestions. The reviewed release
contains a call-name-to-law table; for example, calls involving familiar
collection operations can suggest algebraic properties. This is heuristic
candidate generation, not a proof that a whole caller inherits a callee's law.
Its ordinary directory scan selects `.ex` files; that is not an ExUnit `.exs`
expectation-extraction workflow. [P1, P2]

Its main opportunity here is after meaningful implementation exists, especially
for transformations operating on supplied data. The current discovery example
calls candidate APIs that are not implemented; inspecting that wrapper cannot
recover their absent behavior. The
[earlier MissingSig report](missing-sig-discovery-and-selection-stub-report.md)
also records fixed stub output, not implemented inference.

Suggested laws need domain and composition review. A normalizer may accept
source records and return a different common representation, so applying it
twice may not even be well-typed. Lossy normalization need not have an inverse.
A deterministic set transformation may be independent of order, while repeated
network retrieval need not return the same catalogue as time passes. None of
these properties follows merely from a function name or an internal call.

## Bidirectional Validation in the Proposed Workflow

Use two complementary directions rather than assuming that specification
generation is enough:

| Direction | Input | Proposed review material | Developer's question |
| --- | --- | --- | --- |
| Examples to candidate specifications | Usage code, explicit expected results, and their intended-use context. | General rules, their assumptions, alternatives, and distinguishing cases. | Do these rules capture the intended purpose beyond the original examples? |
| Formal specification to cases | A particular AI-generated Lean description and its assumptions. | Satisfying instances, boundary cases, prohibited outcomes, and gaps in expected behavior. | What behavior does this description actually permit or require? |
| Reviewed specification to implementation checks | An approved contract and an identified implementation. | Executable assertions, generated inputs, and supported proof obligations. | Does the implementation conform within the stated scope? |

The first two directions support validation before implementation. The third
supports verification after the relevant implementation and correspondence
exist. All three require faithful interpretation of the original artifacts.

A candidate that explains independently reviewed examples provides different
evidence from a test generated from that same candidate. Generating both a rule
and its expected cases from one mistaken assumption can preserve the mistake.
Retain developer-written or independently justified examples as a separate
reference, and present unfamiliar generated cases for review.

### A CI Example that Exposes a Missing Decision

Consider synthetic release lines A and B. The fixture describes A's support
endpoint as 2027-06-30 and B's as 2027-12-31. For illustration, independently
reviewed examples require the eligible set `{A, B}` on 2027-06-29 and `{B}`
on 2027-07-01. These are proposed fixtures, not actual lifecycle observations,
an adopted common schema, or a chosen definition of support.

Two candidates remain:

| Candidate | A's inclusion rule | Result for 2027-06-30 |
| --- | --- | --- |
| Inclusive endpoint | Include while reference date is at most the endpoint. | `{A, B}` |
| Exclusive endpoint | Include while reference date is before the endpoint. | `{B}` |

Both fit the two examples. A useful tool would expose the boundary date and
ask which interpretation is justified by the source and intended CI policy.
It would not choose one solely because its existing tests pass. Conversely,
generating boundary cases from an AI-written Lean rule makes an accidentally
inclusive or exclusive definition visible before implementation.

Required versus optional CI targets, security-only maintenance, prereleases,
release-line versus patch coverage, and unknown endpoints provide further
review questions when the supported purpose requires them. Do not implement
all of these distinctions merely because the tool can suggest them.

## Reverse Direction and the Alloy Analogy

The developer's reverse-direction proposal concerns making a Lean description's
meaning inspectable, not only generating regression-test files. A useful result
should identify the originating clause, input conditions, permitted result or
result predicate, and whether the case is proposed, found, checked, or untested.

If a specification allows several outputs, a generated test should check the
allowed relation rather than invent one canonical answer. A failed precondition
does not establish a particular runtime exception. Unsupported semantics,
unresolved obligations, and exhausted search must remain visible.

Alloy offers an existing model-exploration approach to examine in its own right.
The [companion Alloy workflow research](alloy-first-specification-validation-workflow.md)
investigates using it to generate instances, find counterexamples, preserve
model tests, and connect reviewed models to implementation checks. The analogy
does not establish an automatic or semantics-preserving Lean-to-Alloy translator.

The RubyKaigi presentation *From Formal Specification to Property Based Test*
is also relevant prior art: it describes parsing formal specifications and
generating executable PBT code. It does not establish Lean input support or an
Elixir backend. [R3]

## Critical Comparison of Adoption Options

| Option | Value for intended usage | Costs, limitations, and scope |
| --- | --- | --- |
| Keep manual review with existing examples | Immediately usable and preserves developer judgment with little infrastructure. | Candidate alternatives and boundary cases can be missed; retain as a baseline rather than assuming automation is necessary. |
| Reuse PropWise and an existing PBT library | Can suggest implementation properties and reuse established test execution facilities. | Requires suitable implementation and reviewed domains; does not fill the pre-implementation bidirectional validation role by itself. |
| Adapt RubyLemma directly | Could reuse parts of an existing workflow and evidence organization. | Ruby-facing artifacts and dependencies add integration work; compatibility with Elixir and current examples has not been established. |
| Develop a narrowly scoped ExLemma-like facility | Could connect usage examples, formal candidates, generated cases, and developer decisions in this project's workflow. | Adds extraction, semantic correspondence, generation, proof, and maintenance obligations. No efficiency gain or need for a separate OSS has been demonstrated. |
| Use Alloy for the initial exploration and defer a new tool | Offers instance exploration without first building a general Lean-to-test system. | Introduces an additional modeling language; later Lean and Elixir correspondence still require justification. See the companion comparison. |

No option is adopted here. A bounded pilot should address one actual review
question, such as the CI coverage boundary above, and compare the information
it gives the developer with manual review. Consider review effort, useful
ambiguities found, unsupported cases, reproducibility, and maintenance burden.
No measurement has yet been made.

### Complementary Lessons for MissingSig and SpecBound

- **MissingSig:** retain observed call-site constraints separately from type
  generalization, preserve alternatives, and propose additional callers that
  distinguish candidates. A use-site requirement is not an implementation's
  complete accepted domain.
- **SpecBound:** retain the source and interpretation of a library contract,
  distinguish proposed contracts from approved ones, and identify the scope and
  freshness of evidence. Cases must not replace documented external-library
  guarantees with invented behavior.

These are possible design lessons, not changes to either project's API or
implementation. The main workflow investigation remains at EndOfLifeDate level.

## Boundaries and Follow-up Questions

Defer general support for arbitrary Lean, automatic cross-language translation,
live-service modeling, broad lifecycle normalization, autonomous requirement
approval, and new CI gates. No library dependency or existing decision is changed.
Earlier records, prototypes, application source, and intentionally unresolved
checks remain preserved.

Before implementation, review which direction and concrete case to try first,
what evidence must be independent, and what the developer must be able to learn
from a generated case. Then compare reuse and new implementation within that
scope. Passing generated tests alone will not establish successful validation
or completed implementation verification.

## Sources

All sources were consulted on 2026-12-29. Package API observations describe that
check date; repository links below pin the reviewed documentation.

- **H0:** [Hex package search API](https://hex.pm/api/packages?search=property&sort=downloads), also queried with the terms and pagination recorded above. Exact checks: [exlemma](https://hex.pm/api/packages/exlemma) and [ex_lemma](https://hex.pm/api/packages/ex_lemma), both 404.
- **H1:** [AB documentation](https://hexdocs.pm/ab/readme.html).
- **H2:** [StreamData: ExUnitProperties](https://hexdocs.pm/stream_data/ExUnitProperties.html).
- **H3:** [PropCheck documentation](https://hexdocs.pm/propcheck/readme.html).
- **H4:** [Lynx package](https://hex.pm/packages/lynx).
- **H5:** [Theoria 0.8.0 README](https://hex.pm/packages/theoria/0.8.0/files/README.md).
- **H6:** [TLX 0.5.3 README](https://hex.pm/packages/tlx/0.5.3/files/README.md).
- **H7:** [ExUnit OpenAPI package](https://hex.pm/packages/exunit_openapi).
- **H8:** [TypeCheck: specification testing](https://type-check.hexdocs.pm/type-checking-and-spec-testing-with-typecheck.html).
- **P1:** [PropWise package API](https://hex.pm/api/packages/propwise) and [0.5.0 archive](https://repo.hex.pm/tarballs/propwise-0.5.0.tar). Inspected README, parser, pattern detector, law table, and public module. Downloaded archive SHA-256: `0fe0d0896b26ec1da2848779cfc0e9fa776b4ba509ff98b0108614b21102171e`.
- **P2:** [PropWise pinned README](https://github.com/Oeditus/propwise/blob/8fb29593758cb5d24499687a25692ec69dee0ce1/README.md).
- **R1:** [RubyLemma introduction](https://zenn.dev/isseimori/articles/52d2bb2fae3d99), published 2026-12-25.
- **R2:** [RubyLemma pinned README](https://github.com/stockedge/RubyLemma/blob/415f583d81b16fcb8185e1ba1e2969c956b95342/README.md), especially Examples, How it works, At a glance, and Verification scope.
- **R3:** [RubyKaigi 2026: From Formal Specification to Property Based Test](https://rubykaigi.org/2026/presentations/ohbarye.html).
