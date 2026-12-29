# An Alloy-First Workflow for Specification Validation

Date: 2026-12-29.

Status: Research and proposed workflow for developer review. No Alloy adoption,
executable integration, completed analysis, test generation, or Lean correspondence
is claimed.

## Question and Relationship to the ExLemma Thought Experiment

Investigate a development workflow that actually uses Alloy, rather than using
it only as an analogy for a future Lean tool. The immediate application is
EndOfLifeDate's specification and usage validation for CI coverage. This extends
the [RubyLemma, PropWise, and Hex survey](exlemma-rubylemma-propwise-and-hex-survey.md).

The developer's motivating question is: which concrete cases does an AI-generated
formal description imply? Being able to inspect those cases may reveal an
unintended rule before generating the implementation. Alloy's model exploration
is relevant even if a later formalization or proof uses Lean.

## Documented Alloy Facilities

Alloy describes sets, relations, and constraints; its Analyzer searches for
satisfying instances and counterexamples and can visualize them. `run` asks for
instances satisfying the selected conditions. `check` searches for counterexamples
to an assertion under the model's assumptions. The official tutorial uses
generated instances to expose missing constraints and warns that inconsistent
assumptions can make checks succeed vacuously. [A1, A2, A3]

Practical Alloy describes retaining positive and negative instances as model
regression tests using constrained `run` commands. Those tests concern the model;
they are not automatically tests of an Elixir implementation. [A4]

These facilities support both model validation by developer inspection and model
verification against stated assertions. Neither activity by itself establishes
that implementation code conforms to the model.

## Proposed Development Cycle

| Stage | Developer and AI activity | Reviewable result and evidence limit |
| --- | --- | --- |
| 1. State the intended decision | Describe the CI coverage question, source scope, and independently expected scenarios. | Requirements and unknowns; no invented definition of supported coverage. |
| 2. Write a small relational model | Model only the sets and relations needed for that question. Separate assumptions from claims to check. | An identified Alloy revision with rationale for its constraints. AI authorship does not approve its meaning. |
| 3. Explore satisfying instances | Use broad `run` conditions, then focused conditions for nonempty, boundary, and unusual situations. Inspect multiple instances. | Concrete cases that show what the model permits; developer acceptance or rejection is validation. |
| 4. Investigate discrepancies | Determine whether an unexpected instance reflects a missing constraint, an overconstraint elsewhere, or a mistaken expectation. Obtain developer direction before changing the approach. | An explained model or requirement revision, following AGENTS.md's issue-handling policy. |
| 5. Check claims and preserve model tests | Use `check` for assertions and retain agreed positive/negative scenarios as model regression commands. | Counterexamples or scoped absence of counterexamples; satisfiability and meaningful preconditions must also be checked. |
| 6. Review before generating implementation | Explain the model's consequences through ExDoc examples and obtain developer review of the intended behavior. | A reviewed specification with explicitly unresolved cases. No automatic approval from a solver result. |
| 7. Connect implementation checks | Map reviewed instances and properties to ExUnit/PBT cases; use compiler diagnostics, Dialyzer, and Lean/Lynx where appropriate. | Evidence about the selected implementation, plus the limits of model/code and data-representation correspondence. |
| 8. Revisit after changes | Re-explore cases and rerun relevant checks when requirements, models, source mappings, or code change. | Versioned decisions and current evidence rather than stale approval. |

Use cases should stay independent enough to challenge a mistaken model. Adding
every expected property as a global fact and then checking it would defeat that
purpose. Conversely, a model that forbids all interesting inputs can produce
apparently successful assertions without useful evidence.

## A Concrete CI Coverage Question

The [CI scope decision](../decision/0015-limit-semantic-normalization-to-ci-coverage.md)
does not yet decide how to interpret every support phase, endpoint, patch, or
runtime combination. Start with a smaller question: after eligibility has been
justified separately, must the matrix include exactly the eligible versions,
or may it contain additional jobs while still covering all required versions?

Let E be the required eligible-version set and M the selected CI target set:

- Coverage completeness asks for every member of E to appear in M.
- An exact matrix additionally forbids members outside E.

The following is an illustrative Alloy model and proposed commands. It is not
an implemented EOL schema or an observed Analyzer session; it has not been run
in this investigation.

```text
sig Version {}
one sig Catalogue { eligible: set Version }
one sig Matrix { targets: set Version }

pred Complete { Catalogue.eligible in Matrix.targets }
pred NoExtras { Matrix.targets in Catalogue.eligible }
pred Exact { Matrix.targets = Catalogue.eligible }

run { some Catalogue.eligible and Complete and not NoExtras } for 3
run { some Catalogue.eligible and Exact } for 3

assert ExactImpliesComplete { Exact implies Complete }
check ExactImpliesComplete for 3

assert CompleteImpliesNoExtras {
  (some Catalogue.eligible and Complete) implies NoExtras
}
check CompleteImpliesNoExtras for 3
```

The use of sets matches the adopted unordered discovery semantics without
selecting an Elixir representation for every modeled relation. Catalogue and
matrix are roles in this small model, not new public library APIs.

| Proposed command or focused case | Expected review material, not an observed result | Question for the developer |
| --- | --- | --- |
| First `run` | A nonempty eligible set covered by a matrix with an additional target; for example E = {A}, M = {A, B}. | Are extra legacy or preview jobs permitted by the coverage claim? |
| Second `run` | A nonempty exact match; for example E = M = {A}. | Is this representative of a useful accepted case? |
| Check `ExactImpliesComplete` | No counterexample in the selected scope under these definitions. | Does the abstraction match what the actual coverage report will mean? |
| Check `CompleteImpliesNoExtras` | A counterexample with nonempty E and at least one extra target. | Should the requirement be completeness, exactness, or two separately reported properties? |
| A matrix missing a required member | A focused instance with E = {A, B}, M = {A} violates completeness. | How should the caller expose this gap? |
| Missing lifecycle evidence | An unresolved eligibility judgment, requiring a later model extension. | How should uncertainty affect the coverage assessment? Do not silently encode it as E = empty. |

An additional case should explore the support-boundary ambiguity in the companion
report. Do that only after stating whose support and which date interpretation
the fixture represents. This model currently assumes E as input; it does not
derive E from real lifecycle publications or establish that a CI job can run.

## From Instances to Review Examples and Tests

A satisfying instance can become a concrete input/allowed-output example for
developer validation. A counterexample is a witness against a model assertion;
it is not automatically a failing input to the Elixir library. Translate each
case according to the purpose of the selected operation and the reviewed data
mapping.

For example, a coverage-assessment operation might report a missing target,
whereas an operation that constructs a complete matrix should not produce that
same incomplete matrix as a successful output. No such API is selected here.
Expected behavior must come from the reviewed contract, not from calling every
unwanted instance an expected exception.

Keep the model revision, command, scope, relevant constraints, generated instance,
developer interpretation, and any resulting test traceable. Abstract Alloy atoms
such as A and B need a deliberate mapping to synthetic release identifiers.
An arbitrary atom order must not become an ordering contract on a MapSet.

Where a model allows several valid outputs, test the required relation or
allowed result set. Sampled instances do not exhaust all cases. A generated
positive example and a prohibited outcome should be labeled differently, and
no result should be recorded when the analysis has not actually run.

## Critical Comparison with Lean-Centered Alternatives

| Arrangement | Benefit for the current review question | Cost, risk, and open obligation |
| --- | --- | --- |
| Alloy first, then separately formalize selected claims in Lean | Uses existing instance exploration to make relational choices concrete before investing in proofs. | Two representations can diverge. Correspondence is required before an Alloy result is attributed to a Lean description. |
| Lean first, with manual or executable case derivation | Keeps the intended specification in Lean and can reuse executable definitions on supported inputs. | An arbitrary proposition does not supply an executable oracle or generator. Instances, preconditions, and allowed outputs still need supported semantics. |
| Lean first, translated to Alloy for exploration | Could let a developer inspect cases implied by the AI-generated Lean artifact. | Requires a justified translation for a declared subset, including domains, arithmetic, quantification, and effects. An unconstrained AI rewrite does not establish implication from Lean. |
| Shared restricted description emitted to Alloy and Lean | Could reduce repeated authoring once a useful common fragment is established. | Adds another language and two translation obligations; premature before reviewing concrete cases. |
| Manual examples and existing tests without Alloy | Lowest additional setup and review burden. | Provides less automatic exploration of overlooked relational cases; remains a necessary comparison baseline. |

The Alloy-first route deserves a bounded trial for the CI set-coverage question.
This is a research assessment, not an adoption decision or permission to build
translators, CI infrastructure, or a new OSS. Compare the useful questions found
and developer review effort before committing to a larger system.

## Bounds, Failures, and Trust

Record signature scopes and any integer bitwidth or temporal bounds with every
actual analysis. For ordinary bounded checks, absence of a counterexample covers
the chosen model and scope, not arbitrary larger universes. Unsatisfiability,
timeout, solver failure, and unsupported translation are different outcomes.
Increasing a scope is useful evidence but not an unbounded proof. [A2, A3]

Alloy 6 also supports complete temporal model checking for a finite scoped state
space with suitable backends. Therefore it would be inaccurate to describe all
Alloy analysis as limited to a fixed trace length. That capability does not
remove the scoped state-space or implementation-correspondence boundary, and is
not required by the static CI example above. [A5]

For an AI-generated Lean description, the desired output is a case justified
against that description. A case found only in a separately written Alloy model
is evidence about the Alloy model until the connection is established. Checking
Lean and Alloy independently is not a proof that they mean the same thing.

Do not infer deterministic results from relational freedom, or make undocumented
external-library behavior an assumption merely to obtain instances. Relevant
I/O and environmental facts need explicit modeling and evidence; using Alloy
does not automatically solve the external-contract problem studied by SpecBound.

## Scope and Checks for This Research

The work inspected public documentation, existing project records, and related
tool descriptions. No Alloy model, Lean theorem, generated ExUnit test, or
end-to-end tool integration was executed. Examples and expected outcomes are
proposals for review. No performance or productivity improvement is claimed.

The new notes are appended to `research_order` in `mix.exs` for chronological
ExDoc inclusion. Registration and local links were checked statically. The
current execution environment has no Elixir/Mix installation, so `mix docs`
was not run for this delivery. To verify generation in the project environment:

```sh
mix docs --warnings-as-errors
```

## Sources

Consulted on 2026-12-29. Older tutorial examples are used for basic relational
modeling; Alloy 6's documentation supplies the temporal qualification.

- **A1:** [Alloy: purpose and model exploration](https://alloytools.org/about).
- **A2:** [Official file-system tutorial, including underconstraint and overconstraint](https://alloytools.org/tutorials/online/maintext-FS-2.html).
- **A3:** [Official language reference](https://alloytools.org/spec.html) and [scoped assertion checking](https://alloytools.org/tutorials/online/sidenote-format-check.html).
- **A4:** [Practical Alloy: encoding test instances](https://practicalalloy.github.io/chapters/structural-topics/topics/testing-instances/index.html).
- **A5:** [Alloy 6: time horizons and complete model checking](https://alloytools.org/alloy6.html).
