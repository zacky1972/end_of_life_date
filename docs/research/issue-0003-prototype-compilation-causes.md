# Cause Investigation: Prototype Compilation and Unavailable API References

Date: 2026-12-26

Status: Investigation completed for the reported diagnostics; developer direction
is pending. No corrective approach has been selected or applied.

## Scope and Evidence

Following [decision 0010](../decision/0010-investigate-problems-before-corrective-action.md),
investigate [issue 0003](../issues/0003-unavailable-api-blocks-prototype-compilation.md)
before choosing a remedy. Inspect the prototype, checking configuration, parent
source, and decisions, and reproduce the diagnostics without altering them.
This note separates observed results from the interpretation of the development
process. It does not settle the candidate API or validate its intended behavior.

## Reproduction and Diagnostic Comparisons

The documented command, from the repository root, is:

```sh
cd checks/prototypes
mix compile --force --warnings-as-errors
```

The investigation used Elixir 1.21.0-rc.0 and Erlang/OTP 28.5.0.11. The developer's
reported runtime version was not supplied; these versions describe the local
reproduction. Each experiment used a fresh temporary `MIX_BUILD_PATH` to avoid
reusing the existing checking build. No candidate function or scenario was run.

| Experiment | Observed result |
| --- | --- |
| Compile with the current checking configuration | One proposal source was compiled. Both calls reported that `EndOfLifeDate` was unavailable; the command exited with status 1. |
| Compile the unchanged parent `lib/end_of_life_date.ex` separately into a temporary BEAM directory | Compilation succeeded. Its declared public functions, inspected through `__info__(:functions)`, were `[fetch: 0]`. Checks for the two candidate exports both returned `false`. |
| Add that BEAM directory with `elixir -pa` and run the same Mix compilation | The module-unavailable diagnostics remained; exit status was 1. Mix's default code-path pruning explains why merely adding an undeclared path did not supply the module. |
| Repeat the diagnostic comparison with `--no-prune-code-paths`, retaining the temporary parent BEAM path | Both calls were reported as undefined or private, without the module-unavailable explanation; exit status remained 1. |

The last experiment changes only a temporary compiler invocation to distinguish
module availability from function availability. It is not a proposed checking
command or a recommendation to disable path pruning. No project setting was
changed. Temporary BEAMs and build directories were removed afterward, and
hash comparison confirmed that the existing authored files were unchanged.

## Confirmed Technical Causes

| Cause | Repository evidence and interpretation |
| --- | --- |
| The checking project supplies no `EndOfLifeDate` module | `checks/prototypes/mix.exs` selects only `docs/research/prototypes/lib/` through `elixirc_paths` and declares `deps: []`. The source search finds the referenced module in the parent's `lib/`, outside that selection. A shared repository and namespace do not make the parent an implicit dependency. |
| The parent does not implement the candidate functions either | `lib/end_of_life_date.ex` defines the earlier `fetch/0` placeholder. Neither the source search nor the export inspection finds discovery or product-specific combined retrieval/parsing functions. Making that existing module available therefore does not resolve both calls. |
| The wrapper namespace does not supply its callees | `EndOfLifeDate.Proposals.DiscoveryAndSelection` is a distinct module, but its body explicitly calls `EndOfLifeDate.list_product_ids()` and `EndOfLifeDate.fetch_and_parse(product_id)`. Naming the wrapper separately does not define or redirect those references. |
| Strict warning handling makes these unresolved calls fail compilation | The project sets `warnings_as_errors: true`, and the documented command also uses `--warnings-as-errors`. Those settings expose the unresolved references as a failed check; they do not cause the references to be missing. |

The source-selection path is working: the reported file and its two call sites
were reached. The evidence does not identify a syntax error, an HTTP failure,
or a demonstrated API type mismatch. The source currently contains module and
function definitions, and compilation does not invoke the scenario's `run/0`.

## How the Project Reached This State

| Record | Relevant fact |
| --- | --- |
| [Decision 0005](../decision/0005-introduce-fetch-contract-and-dialyzer.md) | Introduced only the earlier no-argument `fetch` placeholder and deferred the component functions. |
| [Issue 0001](../issues/0001-requirements-gaps-in-product-discovery-and-composition.md#a-scenario-must-include-discovery-and-selection) | Presented discovery and selection using provisional function names, explicitly noting that the functions and their contracts were not implemented. |
| [Decision 0007](../decision/0007-select-independent-prototype-checks-and-validate-usage.md) | Selected an independent checking project, with workflow validation pending. Independence did not itself specify how the candidate API would be supplied. |
| [Decision 0008](../decision/0008-place-the-discovery-and-selection-validation-example.md) | Required placement of that scenario as a real module, while preserving its provisional status. It did not define the missing callees. |
| [Decision 0009](../decision/0009-start-with-compiler-only-prototype-checks.md) | The assistant selected a dependency-free project, deferred a parent dependency, and documented the unavailable references as expected. |

**Process interpretation:** a scenario that intentionally referred to an
unimplemented interface was promoted into a compilation target without first
establishing where that interface would come from. The assistant treated an
isolated checking project as a dependency-free project and proceeded with the
known missing boundary. Those are separate design choices: the developer's
request for compiler-only checks did not itself require the absence of domain
API dependencies or definitions.

Recording the failure as expected preserved an honest result, but did not resolve
that prerequisite or establish type coverage across the calls. The unresolved
boundary should have been investigated and presented for developer direction.
This interpretation follows the recorded sequence; it does not infer unrecorded
developer intent or attribute the assistant's configuration choice to the developer.

## Limits of the Type-Checking Evidence

The compiler reached the proposal and diagnosed unavailable references. It can
still report supported diagnostics within that source, but this run does not
establish consistency between those calls and the intended implementations.
The broad wrapper specification `@spec run() :: {:ok, term()}` does not supply
the missing functions, define their data schema, or demonstrate error behavior.

Elixir's typespec notation and its compiler's set-theoretic type system must
also be distinguished. A proposal to add `@spec` declarations or stubs is not
by itself evidence that the compiler has checked the intended contracts.
No such remedy was implemented or evaluated as a design choice in this investigation.

## Questions for Developer Direction

- What should a successful compiler check establish at this proposal stage,
  given that the candidate API remains unimplemented?
- Should the next task compare ways to supply the candidate interface, refine
  its contracts first, or investigate another boundary? What scope should that
  work have?

Issue 0003 remains open. The prototype, checking configuration, parent source,
README, earlier decisions, and issues are preserved. Selecting or applying a
corrective approach awaits developer direction under AGENTS.md step 6.

## Technical References

The installed 1.21.0-rc.0 Mix source was inspected at
`lib/mix/lib/mix/tasks/compile.ex` and `lib/mix/lib/mix/tasks/compile.elixir.ex`
within the Elixir distribution. The following official pages were also consulted;
they displayed version 1.20.5 at the time of this investigation and supplement,
rather than replace, the observed 1.21.0-rc.0 results:

- [Mix compilation and code-path pruning](https://mix.hexdocs.pm/Mix.Tasks.Compile.html).
- [Elixir source selection and compiler warning handling](https://mix.hexdocs.pm/Mix.Tasks.Compile.Elixir.html).
- [Typespecs and their distinction from set-theoretic types](https://elixir.hexdocs.pm/typespecs.html).

## Follow-Up: Mock API Proposal and Critical Assessment

Added: 2026-12-26.

The preceding pending-direction statements describe the initial investigation.
The developer has now proposed supplying a mock and requested a critical
assessment. This follow-up records that proposal; it does not implement the
mock or select its concrete arrangement.

### Proposed Purpose and Boundary

Provide a controlled substitute for the two candidate API operations so that
the discovery and selection caller can be compiled without implementing real
retrieval or changing the preserved parent library. Keep the assumed inputs,
outputs, and synthetic responses explicit and provisional. A completed
production API specification need not precede such a proposal: the mock can
make assumptions concrete for validation instead of silently finalizing them.

Under those aims, a mock directly addresses the missing boundary. Adding the
unchanged parent alone was shown to be insufficient, implementing production
retrieval would exceed the present stage, and suppressing warnings would not
provide the requested checking evidence. This supports the developer's proposed
direction; it does not establish that there is only one possible mock design
or that a particular mocking library is required.

Here, "mock" means a controlled substitute. A fixed-response implementation
would more precisely be a stub; checking invocation counts or arguments at
runtime would require additional expectations and execution. Compilation alone
does not perform those runtime checks.

### Concrete Responses for Review

The following are hypothetical mock responses, not fetched EOL data or accepted
contracts. `synthetic_data` denotes a payload whose schema is still to be reviewed.

| Supplied responses | Consequence for the current caller if executed |
| --- | --- |
| Discovery returns `{:ok, ["elixir", "python"]}` and the combined operation returns `{:ok, synthetic_data}` for `"elixir"` | Membership succeeds, and the wrapper returns `{:ok, synthetic_data}`. The response does not establish that the real API accepts this contract. |
| Discovery returns `{:ok, ["python"]}` | The membership match raises `MatchError`; the combined operation is not reached. |
| Either operation returns `{:error, reason}` at its call site | The corresponding success match raises `MatchError`. A successful mock fixture alone would hide this limitation. |

These examples support review of intended use. Their execution and assertions
would be separate work; the current compiler-only command does not run them.

### Critical Assessment of the Proposal

| Criterion | Benefit | Limitation or condition |
| --- | --- | --- |
| Usability and caller effort | Makes the existing scenario available for concrete review without live service setup. | The hard-coded ID and hard matches remain design questions. A mock does not improve that interaction by itself. |
| Compiler coverage | A compile-visible substitute can resolve the missing module and function references and expose supported diagnostics against its implementation. | Availability is necessary but not sufficient for useful type coverage. Inspect what the selected compiler actually infers; do not equate `@spec` declarations with enforced contracts. |
| Assumptions and contract fidelity | Makes provisional response shapes visible before production work. | A caller and mock can agree on the same mistaken contract. Compatibility with the eventual library and upstream data still needs independent review. |
| Failure behavior | Controlled responses can make missing products and errors reproducible. | Compilation does not assert those runtime outcomes. One always-successful response leaves the error paths unreviewed. |
| Runtime and maintenance cost | A static substitute can avoid network access and additional dependencies. | Fixtures and provisional contracts must be maintained as requirements change. Framework-based expectations add setup and dependencies. |
| Scope of guarantees | Separates checking the caller against a proposed boundary from implementing the actual service integration. | A passing compilation would cover the substitute and caller only, not HTTP behavior, parsing, data accuracy, or the real implementation. |

A constant success fixture can also make inferred behavior narrower than the
intended API, including making other branches appear impossible. More generic
dispatch can instead leave behavior too opaque for useful inference. Neither
fixture simplicity nor the label "mock" establishes the desired type coverage.
The exact compiler result would need to be observed after an arrangement is
selected and implemented.

### Mock Arrangements Still Requiring a Choice

| Arrangement | Benefit and trade-off |
| --- | --- |
| Compile a static substitute named `EndOfLifeDate` only in the independent checking project | Preserves the current call sites. It must remain isolated from the real module to avoid redefinition or accidentally checking the substitute when the real implementation was intended. |
| Use a distinct proposal mock module with an explicit static alias in the caller | Makes the substitute's identity clear and avoids defining the application's module name. It changes the caller's binding and therefore needs an explicit, reviewable prototype change. |
| Generate a mock from a behaviour using a library such as Mox | Can support explicit callbacks and later runtime expectations. It introduces a dependency and contract setup; the generated module must be compiled early enough, and its inferred typing and runtime expectations cannot be assumed to have been checked by compilation. |

In particular, a mock defined only when a test helper runs does not satisfy a
standalone compilation's availability requirement. Mox's official documentation
explicitly discusses compiling mock definitions with project sources when they
are needed during compilation. That guidance is relevant to the timing issue,
not a recommendation to install Mox for this compiler-only stage.

### Remaining Review and Implementation Status

The proposal is to make a provisional API boundary available through a mock,
not merely to obtain a green command. Before implementation, the developer
still needs to review the assumed responses, the module binding and isolation,
and what a successful compiler check should establish. Runtime test execution
and adoption of a mocking framework are separate choices.

No mock has been created, no dependency or compilation path has been changed,
and no mock-based compilation or scenario execution has been observed. Issue
0003 remains open. The earlier cause investigation is preserved unchanged.

Additional references consulted for this follow-up:

- [Mox: compile-time requirements](https://mox.hexdocs.pm/Mox.html#module-compile-time-requirements), displayed version 1.2.0.
- [Elixir: gradual set-theoretic types](https://elixir.hexdocs.pm/gradual-set-theoretic-types.html), displayed version 1.20.5; the installed compiler remains 1.21.0-rc.0, and no new compiler experiment is claimed here.

## Follow-Up: Is Compiler Type Checking Useful at This Proposal Stage?

Added: 2026-12-26.

The developer requested a critical assessment of using `mix compile` itself,
rather than assuming that obtaining a clean compilation is already the right
objective. The preceding mock proposal was conditional on supplying the missing
boundary for that objective. This section examines the premise without changing
the prototype, checking policy, or earlier assessment.

### Separate the Questions Being Asked

The command can report compilation problems and supported inferred-type
diagnostics. Those are different from checking every declared `@spec`, executing
the discovery and selection scenario, and validating its usefulness.

For the current wrapper, two references are unavailable, the product ID is
hard-coded, and the final payload is forwarded without inspecting its fields.
A compiler warning can expose the unavailable references. A clean compilation
would not decide whether mandatory discovery is convenient, whether callers
want exceptions on ordinary failures, or which lifecycle-data representation
serves them. The wrapper also contains no operations on release fields or dates
through which to check their proposed structure.

### Observed Compiler Capabilities and Limits

Three isolated diagnostic probes were compiled with Elixir 1.21.0-rc.0 and
Erlang/OTP 28.5.0.11. Each used a fresh temporary dependency-free Mix project,
default `lib/` source selection, and warnings-as-errors, with this command:

```sh
mix compile --force --warnings-as-errors
```

The probes below are research examples, not proposal files or API mocks.
Their temporary sources and builds were removed after observation.

```elixir
defmodule CompilerAssessment.IncompatibleOperation do
  def run(value) when is_binary(value), do: value + 1
end
```

```elixir
defmodule CompilerAssessment.TypespecMismatch do
  @spec run() :: integer()
  def run, do: "synthetic"
end
```

```elixir
defmodule CompilerAssessment.Selection do
  def run(product_ids) when is_list(product_ids) do
    true = "elixir" in product_ids
    {:ok, :selected}
  end
end
```

| Probe | Observed compilation | Interpretation |
| --- | --- | --- |
| Binary-guarded argument used in addition | Exit 1, with an incompatible-types warning for `Kernel.+/2`. | Compiler inference can detect a concrete contradiction between a guard and an operation. |
| Integer return typespec with a string implementation | Exit 0, with no warnings. | This declared return contract was not enforced by the tested compiler. A clean command cannot be reported as proof of typespec conformance. |
| List-guarded membership and success match | Exit 0, with no warnings. A separate invocation with `[]` raised `MatchError`. | Supported compilation diagnostics do not eliminate data-dependent failure. Whether that failure is appropriate remains a usage-design question. |

Only the last probe's local function was executed to observe that exception.
The existing discovery and selection prototype was not run, and no external
service or mock was used. These small observations establish particular
capabilities and counterexamples, not a comprehensive evaluation of the type
system or a finding that all other diagnostics are absent.

### Benefits, Costs, and Risks for This Scenario

| Criterion | Benefit | Cost or limitation at the current stage |
| --- | --- | --- |
| Early feedback | Detects unavailable references and supported inferred-type contradictions before running the scenario. | The current run repeats two already-known availability gaps; it has not exposed an additional type inconsistency in the candidate API. |
| Contract checking | Can inspect operations against information inferred from available code. | The observed typespec mismatch passed. A caller and mock may compile while sharing an incorrect assumption, and the wrapper's payload forwarding provides little schema-sensitive code to inspect. |
| Usage validation | Keeps the example in valid Elixir and makes technical assumptions visible. | Cannot judge discovery effort, selection interaction, useful output, or appropriate failure handling. These still require developer review of examples and expected outcomes. |
| Reproducibility | A local, isolated compiler invocation can provide repeatable diagnostics without live retrieval. | Compiler versions and available modules affect results. A mock adds a boundary and fixtures to maintain before those checks can succeed. |
| Iteration and maintenance | Once meaningful targets exist, the standard command can be reused as the proposal changes. | A separate project, source paths, provisional definitions, and toolchain coordination create setup and maintenance work. No performance benchmark or net time saving has been measured. |
| Strict failure policy | `--warnings-as-errors` makes an observed warning visible as a failed check. | Treating every provisional reference as an immediate release gate can shift effort toward satisfying scaffolding rather than evaluating the proposed use. Disabling warnings would not provide the missing evidence either. |

Forcing recompilation refreshes compiler feedback; it does not add input cases,
runtime assertions, contract enforcement, or evidence of usefulness. The key
question is which plausible defect in this particular proposal the additional
scaffolding would help detect.

### Compare Checking Strategies Before Selecting One

The criteria here are the question answered, prerequisites, caller-review value,
and maintenance cost. These are options for assessment, not changes to the
current workflow.

| Strategy | Evidence and benefit | Trade-off |
| --- | --- | --- |
| Continue compiling the current incomplete proposal | Preserves direct evidence of unavailable references and can report new local diagnostics after edits. | Repeating the known failure supplies little new evidence about usage or API types; a clean result is not currently obtainable. |
| Review the usage and use syntax parsing while the interface is provisional | Concentrates on the calling sequence, expected results, and valid syntax with little scaffolding. | Parsing alone does not check remote function availability or inferred type compatibility. Compilation feedback would be deferred or recorded separately. |
| Compile against a reviewed static mock | Supplies a concrete provisional boundary and enables supported checks against that substitute. | Requires explicit assumptions and isolation. Its value depends on the information inferred and consumed by the caller; passing does not establish compatibility with the eventual implementation. |
| Add executable mock scenarios later | Can assert the selected ID, controlled results, and observed failure behavior. | Requires test design and execution beyond the present compiler-only scope; it still cannot establish that the mocked contract fits the real service. |
| Defer a clean compilation requirement until the interface is sufficiently concrete | Avoids creating a substitute solely to clear known warnings. | Delays some feedback and needs a clear condition for returning to compilation. |

### Assessment and Questions for Developer Direction

Compiler checking has demonstrated value as a supplementary source of early
feedback. At present, its specific observed result for this proposal is an
availability failure. The evidence does not justify treating a clean command
as the primary acceptance criterion for usage validation or typespec compliance.

The mock proposal remains relevant if the developer wants to inspect the caller
against a concrete provisional implementation. Its cost should be justified by
the assumptions to be reviewed or defects to be detected, rather than by the
wish to turn the command green. A mock need not be created merely because
compilation is technically possible.

The developer should determine whether a clean compilation is required now,
what additional evidence it should provide, and whether the next task concerns
mock design, usage review, or another checking strategy. No strategy is adopted
by this research addition. Issue 0003 remains open; code, configuration,
dependencies, and earlier records are unchanged.

The official Mix compiler, typespec, and gradual-type references cited above
were revisited. Their displayed version remained 1.20.5; the probe results
above specifically describe the installed 1.21.0-rc.0 compiler.

## Provisional Decision: Base Proposal Checks on Mocked Tests

Added: 2026-12-26.

Status: Provisional developer direction; usage review and implementation are
pending. This section records a proposal within the research document.

### Provisional Decision and Scope

For this proposal stage, do not use a separate `mix compile` invocation as a
type-checking step or acceptance gate. Instead, make executable scenarios using
controlled mock responses and `mix test` the basis of proposal checking.
Review those scenarios and expected outcomes against the intended usage before
implementing the checking workflow.

This concerns the discovery and selection prototype. It does not abandon the
project's later use of compiler diagnostics, Dialyzer, or Lynx for implementation
verification, and does not make tests a substitute for developer validation.

The proposed future entry point, from the repository root, would be:

```sh
cd checks/prototypes
mix test
```

This is a future workflow, not a currently working test suite. The checking
project has no supplied mock or prototype tests, and its source and test loading
arrangements still need to be specified. Running the root application's tests
would not automatically exercise this separate project's prototype.

### Compilation Still Occurs During Testing

`mix test` normally compiles the project before loading the test helper and
running tests. Thus, omitting a separate type-checking command does not disable
the compiler's ordinary diagnostics or remove the need to supply referenced
modules. The installed 1.21.0-rc.0 test-task source confirms that compilation
precedes loading `test_helper.exs`.

In the current project, `elixirc_options: [warnings_as_errors: true]` still
applies. Merely replacing the command would leave the unavailable-reference
failure before any tests run. A later implementation must make the chosen mock
boundary available at the required stage, with an explicit loading and binding
arrangement. Runtime expectations alone do not resolve that prerequisite.

The provisional decision does not select warning suppression, `--no-compile`,
or `--no-verification` as a workaround. The treatment of incidental compiler
warnings must remain explicit when the test workflow is designed.

### Candidate Test Scenarios for Validation

Tests should invoke the actual proposal wrapper and assert its result or
exception against controlled responses. Tests that call only the mock would
not check the scenario. The payload below is synthetic and its schema remains
provisional.

| Controlled situation | Candidate assertion and evidence |
| --- | --- |
| Discovery supplies `"elixir"`, and combined retrieval/parsing succeeds | The wrapper passes `"elixir"` to the combined operation and returns `{:ok, synthetic_data}` with the supplied payload preserved. |
| Discovery succeeds without `"elixir"` | The current wrapper raises `MatchError`; the combined operation is not invoked. |
| Discovery returns `{:error, reason}` | The current wrapper raises `MatchError` before invoking the combined operation. |
| Discovery includes the selected ID, but the combined operation returns `{:error, reason}` | The current wrapper raises `MatchError` after the selected ID is passed to that operation. |

The exception assertions would characterize today's sketch, not approve those
exceptions as the intended error policy. The developer may reject them during
validation and direct a different contract. Interaction assertions should cover
requirements relevant to the scenario, without freezing incidental details or
preventing future designs such as caching without an explicit requirement.

### Critical Assessment of the Provisional Decision

| Criterion | Benefit | Limitation or cost |
| --- | --- | --- |
| Observable behavior | Assertions can establish results, exceptions, and relevant interactions for the supplied cases. This addresses data-dependent behavior that a clean compilation did not establish. | Evidence is limited to the executed inputs and assertions; it does not cover all possible values or enforce every typespec. |
| Usage validation | Concrete scenarios and expected outcomes make the proposed interaction easier for the developer to review. | Passing tests establish agreement with their expectations, not that the expectations serve the intended purpose. Hard-coded selection and mandatory discovery still need review. |
| Independence from the live service | Controlled responses make success and failure cases repeatable without network access. | The caller, mock, and assertions may share the same mistaken contract. Real-library and upstream compatibility need separate evidence later. |
| Failure diagnosis | A failed assertion can identify the case and expected outcome directly. | Compilation or mock setup can fail before execution. A mock-framework error must not be reported as evidence that the scenario's behavior was checked. |
| Test isolation | Independent cases can make each assumption and outcome visible. | Shared mock state or module replacement can contaminate other cases. The binding, lifetime, and concurrency policy require deliberate design. |
| Effort and maintenance | Existing ExUnit assertions can express the desired observations without a dedicated type-checking command. | There is still work to supply the mock, configure test discovery, maintain fixtures, and revise expectations as contracts change. No reduction in total effort has been measured. |

The principal gain is a change in evidence: from whether code compiles to
whether the proposed caller behaves as expected in explicitly supplied cases.
The principal risk is circular validation, where an invented mock response and
an equally invented assertion agree. Trace each case to a reviewed usage
requirement and keep synthetic assumptions visible.

### Comparison with Other Checking Emphases

| Emphasis | Fit at this stage and trade-off |
| --- | --- |
| Separate compiler type-checking gate | Provides supported static diagnostics, but has not established the caller's runtime outcomes and currently stops at unavailable references. Not the proposed basis for this stage. |
| Mocked `mix test` scenarios | Provides concrete behavioral evidence for developer review, at the cost of a controlled boundary and maintained cases. Provisionally preferred. |
| Tests plus a separate static-analysis stage | Could add complementary evidence once the relevant implementation and contracts exist. Adds setup and scope, and is deferred from this provisional workflow. |

### Conditions for Reviewing the Proposal

Before implementation, review the scenarios, expected error policy, mock
identity and loading arrangement, test locations, and intended assertions.
A later execution report should identify the proposal invoked, tests actually
run, results, and untested boundaries. A zero-test run or assertions confined
to the mock are not evidence that the proposal was exercised.

Revisit the provisional direction if the scenarios fail to represent intended
usage, mocking assumptions diverge from the developing interface, or static
diagnostics can address a newly identified risk more directly. No threshold or
trigger for adopting additional checking tools is decided here.

This addition does not implement a mock or tests, change `mix.exs` or the README,
replace earlier decisions, or close issue 0003. Decision 0009 and the documented
compiler command remain the implemented state until a later authorized change.
No new mock-based test execution or successful test result is claimed.

Additional references consulted for this provisional decision:

- [Mix test task](https://mix.hexdocs.pm/Mix.Tasks.Test.html), displayed version 1.20.5; compilation order was also checked in the installed 1.21.0-rc.0 source at `lib/mix/lib/mix/tasks/test.ex`.
- [ExUnit assertions](https://ex-unit.hexdocs.pm/ExUnit.Assertions.html), displayed version 1.20.5.
- [Mox compile-time requirements](https://mox.hexdocs.pm/Mox.html#module-compile-time-requirements), displayed version 1.2.0; no mocking framework is selected by this proposal.

## Revised Proposal: Mathematical Contracts, Domains, and Rejection Cases

Added: 2026-12-26.

Status: Provisional research direction; mechanized formalization, tool selection,
and proof checking have not been performed.

The developer proposes setting aside the preceding mocked-test direction for
this stage. First describe an interface contract mathematically that can connect
to the prototype, and check their consistency. Next describe a domain compatible
with that contract, then have the developer and AI examine cases within the
domain that should not be accepted. Consider Lean and Lynx as tools for that
work. Earlier sections remain as the record of the previous proposals.

### 1. Connect the Caller to a Mathematical Interface Contract

Begin with symbolic carriers for identifiers, payloads, and errors, leaving their
concrete schemas open. Let $I$ be identifiers, $V$ payloads, and $E_D$ and $E_F$
the discovery and combined-operation error carriers. The current caller fixes
$p_0$ to the identifier represented by `"elixir"`; it does not accept a product
argument or implement an interactive selection mechanism.

Use distinct tagged constructors, corresponding to the proposed Elixir tuples:

$$
R_D = \mathsf{Ok}(\operatorname{List}(I)) \sqcup \mathsf{Err}(E_D),
\qquad
R_F = \mathsf{Ok}(V) \sqcup \mathsf{Err}(E_F).
$$

Represent the allowed replies by relations $C_D \subseteq R_D$ and
$C_F \subseteq I \times R_F$. These describe possibilities, not deterministic
mock responses. Start by checking how each tuple match, membership operation,
and return in the actual caller corresponds to the contract. In particular,
`{:error, reason}` is a normal operation result, whereas a failed success match
raises an exception in this caller. Those outcomes must remain distinct.

One proposed consistency obligation is the existence of a possible success:

$$
\exists L, v,\quad
C_D(\mathsf{Ok}(L)) \land p_0 \in L
\land C_F(p_0,\mathsf{Ok}(v)).
$$

This is a witness obligation, not an already established theorem. It makes the
need for an inhabited payload carrier and compatible replies explicit. It does
not prove that every allowed execution succeeds. If either contract admits
errors or discovery can omit $p_0$, a universal no-exception claim for the current
caller would be unjustified. Such a claim would need stated preconditions or a
separately directed change to the caller.

This initial sketch concerns terminating calls returning tagged values. If
callee exceptions, divergence, or timeouts are relevant, extend the outcome
model explicitly rather than claiming that the sketch covers them. Mathematical
satisfiability, safe composition under assumptions, and correct implementation
of a contract are separate obligations.

### 2. Describe the Domain Without Hiding Unwanted Cases

After the interface sketch, define an ambient space $U$ of source observations
and call traces, including raw response values where appropriate. Since the
prototype is `run/0`, this primarily describes its environment and replies,
not a newly invented function argument. Define a representation relation from
raw Elixir values to the symbolic carriers and a predicate $P_C$ for contract
conformance and valid call order. The proposed contract domain is:

$$
D_C = \{u \in U \mid P_C(u)\}.
$$

Review identifier representation, collection shape, payload meaning, and error
outcomes as refinements of the initially symbolic carriers. State which are
caller responsibilities and which are promises of the supplied operations.
Do not define $D_C$ as merely the traces on which the caller already succeeds.

The model must record that the combined operation is not called after discovery
failure or failed membership. It must also avoid assuming that discovery and
retrieval observe one immutable source snapshot: membership in an earlier list
does not itself ensure that a later retrieval succeeds.

Show that the modeled domain is nonempty, exhibit the success witness, and retain
representative negative cases. If malformed responses are excluded by a typed
contract, record that exclusion as a boundary assumption or a separate obligation
on the supplying operation; it is not evidence that this caller rejects them.

### 3. Review What Must Not Be Accepted Within That Domain

Let $N_\theta(u)$ mean that the developer-reviewed policy $\theta$ requires
the case not to be accepted, and let $S(u)$ mean that the modeled caller returns
a successful library result. A proposed rejection obligation is:

$$
\forall u \in D_C,\quad N_\theta(u) \Rightarrow \neg S(u).
$$

The developer and AI must determine $N_\theta$ from intended usage independently
of $S$. Defining it as the negation of success would make the statement circular.
Keep unresolved cases explicitly undecided, and require witnesses for agreed
negative categories so that the obligation cannot pass only because there are
no such cases in the domain.

| Case for joint review | What the contract and rejection discussion must distinguish |
| --- | --- |
| Discovery omits the selected identifier | The current caller raises `MatchError` and does not retrieve details. Decide whether this is the desired rejection outcome or whether another error contract is needed. |
| Retrieval succeeds with data for another product or with a semantically unsuitable payload | The caller forwards the data unchanged. If a reviewed policy requires rejection and the loose contract permits this reply, the proposed rejection property has a counterexample. Do not exclude it silently to obtain a proof. |
| Retrieval fails after the identifier was listed | This can be an ordinary environmental failure, not a contradiction in the interface. Decide how failure is represented and whether an exception satisfies the intended policy. |
| Dates or lifecycle status are unknown, incomplete, or source-dependent | These are candidates for discussion, not automatically invalid values. Define the intended meaning before deciding whether to accept, reject, or preserve uncertainty. |
| A raw response does not fit the abstract representation | Identify an outer validation or representation obligation. A theorem restricted to $D_C$ makes no claim about raw cases excluded from it. |

Not returning success, returning an informative error, raising an exception,
and failing to terminate are different properties. Specify which one is wanted
for each category. A counterexample should prompt developer review of the
contract, domain, policy, or caller, rather than automatic adjustment of the
assumptions until the proof succeeds.

### Tool Roles and Connection to Elixir

| Approach | Useful role | Boundary and cost |
| --- | --- | --- |
| Standalone Lean model | Express contracts, domain predicates, witnesses, composition obligations, and rejection properties before supplying executable API implementations. | A proof concerns the mathematical model. Relating it to the Elixir caller still requires an explicit correspondence argument, and the model can encode a mistaken requirement. |
| Lynx for supported Elixir definitions and laws | Can connect properties to translated program code and reason within its Erlang/Elixir model. | Requires available, translatable definitions and compatible toolchains. Missing API implementations and external HTTP behavior do not become verified merely by naming them in a law. |
| Lean model followed by a program-connection stage | Separates specification reasoning from a later refinement or correspondence argument for suitable Elixir code. | Adds a proof boundary and maintenance work. Proving the abstract contract alone does not discharge the later connection obligation. |

The inspected Lynx source documents both `Lynx.Case`, using ExUnit's runner,
and a direct verification API, `Lynx.verify/3`. Thus Lynx does not inherently
require choosing `mix test` as the proof entry point. Direct invocation still
needs its runtime, translated program definitions, and Lean infrastructure;
it does not remove compilation or translation requirements. If avoiding all
Mix-based execution is a goal, that is an additional tool-selection constraint
to review, rather than a property already established by this proposal.

No workflow is selected here, and no installation is requested. In particular,
the earlier checking project is not repurposed or supplied with a mock. An
abstract Lean model could precede any such infrastructure work.

### Critical Assessment

| Criterion | Benefit | Limitation or risk |
| --- | --- | --- |
| Explicit assumptions | Contracts and domains expose what the caller expects without first fabricating concrete service replies. | A formal contract still embodies assumptions; replacing a mock with predicates does not establish their truth. |
| Coverage | Quantified properties can address all modeled cases under stated assumptions instead of a finite fixture list. | Overly restrictive domains, impossible preconditions, or empty negative categories can yield vacuous claims. Witness obligations and explicit exclusions are necessary. |
| Rejection analysis | Forces discussion of well-formed but unacceptable outcomes, not only success paths and malformed inputs. | The developer must supply the intended policy. AI-generated rejection conditions may be wrong even when a theorem about them is proved. |
| Contract consistency | Existence witnesses and composition obligations can expose contradictory promises and missing preconditions early. | One successful witness does not prove universal safety, totality, termination, or consistency of an arbitrary added axiom set. |
| Code correspondence | A trace model can make the current matching and call order precise; later supported translation can strengthen the connection. | Omitting Elixir exceptions, representation details, or environmental changes can make a proof irrelevant to the actual caller. Live service correctness remains outside the modeled guarantee. |
| Effort and maintenance | A small relational model can clarify unsettled choices before production implementation. | Learning and maintaining definitions, proof obligations, translations, and toolchain versions costs effort. Start with the smallest obligations that inform a real design question; no efficiency improvement is claimed yet. |

Formal derivation can verify a stated model and make counterexamples precise.
Developer review of contracts, domains, and negative cases remains validation.
Kernel acceptance cannot decide whether the intended use was modeled correctly.

### Review Deliverables and Current Status

The proposed next deliverables are a source-to-model mapping, interface
relations and composition obligations, an explicit domain with inclusion and
exclusion reasons, and a developer-reviewed list of negative and undecided
cases. Record each obligation's assumptions, witness or counterexample, and
whether it is merely stated, checked in a model, or connected to program code.

If Lean proofs are later implemented, report their checked results and trusted
assumptions. Do not count `sorry` or unreviewed added axioms as completed proofs;
audit dependencies using facilities such as `#print axioms`. A failed proof
attempt or unsupported Lynx translation is an unresolved result, not a proof
of correctness or by itself a proof that the property is false.

The formulas above are proposed mathematical descriptions for review. No Lean
file, Lynx law, checked proof, or code-correspondence proof has been produced.
Only this research document is extended; the prototype, checking configuration,
README, earlier decisions, and issues remain unchanged. Issue 0003 stays open.

Additional primary references consulted for this revision:

- [Lean propositions](https://lean-lang.org/doc/reference/latest/The-Type-System/Propositions/) and [axioms and dependency auditing](https://lean-lang.org/doc/reference/latest/Axioms/).
- [Lynx module source](https://github.com/josevalim/lynx/blob/main/lib/lynx.ex), inspected for the verification APIs, translation boundary, and limitations.
- [Lynx project configuration](https://github.com/josevalim/lynx/blob/main/mix.exs) and [Lean toolchain](https://github.com/josevalim/lynx/blob/main/lean-toolchain): the inspected `main` files report version 0.4.0 and Lean 4.36.0. These observations do not pin or install a release; select a compatible revision before later implementation.

## Design Options for Learning and Maintenance Costs

Added: 2026-12-26.

The developer singled out the previous effort-and-maintenance response for
further consideration. In particular, starting with the smallest obligations
is not an adopted policy. This section compares that approach with ways to
reduce learning and maintenance work while retaining the intended reasoning
about contracts, domains, and non-acceptance. Other assessments above remain
unchanged. No mitigation or implementation is selected here.

### Compare Cost at a Stated Level of Coverage

Separate learning, model construction, proof development, code correspondence,
environment maintenance, and developer review. They have different causes and
may need different measures. Automating proof authoring, for example, can shift
work into reviewing generated definitions rather than remove it.

Keep an explicit inventory of the intended obligations: caller-contract
correspondence, a compatible success witness, the domain and its exclusions,
negative-category witnesses, and the reviewed non-acceptance properties.
Distinguish obligations stated, checked in the model, and connected to code.
Reducing that inventory is a change of scope, not evidence of lower cost for
the same result. "Complete" below means the inventory for this scenario and
its agreed model, not all future library features.

### Countermeasure Options and Critical Comparison

All expected cost effects below are design hypotheses, not measured savings.
The criteria are initial learning and setup, recurring maintenance, developer
review, and the effect on the stated coverage and assumptions.

| Option | Concrete use in this proposal | Expected cost effect | Trade-off and review requirement |
| --- | --- | --- | --- |
| O1. Start with a few selected obligations | First mechanize a success witness and one agreed rejection category, leaving the rest explicitly pending. | Limits the initial learning and setup task. | Does not itself reduce the total work for complete coverage. Later obligations may require redesign of the initial model. This is one scheduling choice, not the default response to cost. |
| O2. Plan the whole scenario, then divide proofs into modules | Map all agreed obligations before proof construction; separate interface composition, representation, domain membership, and rejection reasoning. | Adds initial design work but can expose shared requirements and reduce repeated modeling or late restructuring. | An early inventory may still be wrong or incomplete. Review it against the intended use, and keep later discoveries visible rather than treating the plan as proof of completeness. |
| O3. Reuse contract and proof patterns | Share definitions and lemmas for tagged results, contract composition, domain witnesses, and non-acceptance; instantiate them for discovery and retrieval. | Moves repeated proof work into maintained common components. | Building or learning a reusable library costs effort, and premature generality can obscure this caller's exceptions or assumptions. Review the hypotheses of every reused result. |
| O4. Maintain one authoritative contract with generated derivatives | A reviewed contract source could supply documentation, obligation summaries, and correspondence skeletons instead of separately editing each representation. | Could reduce transcription and synchronization work. | Requires a generator and an explicit choice of authority. Generated documentation must preserve meaning, and a generated proof skeleton remains unproved. Deriving every artifact from the same mistaken source does not provide independent validation. |
| O5. Delegate mechanical authoring and repair to AI and checked proof automation | The developer reviews the contracts, domains, and rejection policy; AI proposes definitions, proof scripts, and explanatory material under those constraints. | Can reduce manual syntax work and repeated proof-script construction. | Semantic review and checker execution remain necessary. AI must not weaken a theorem, shrink the domain, add assumptions, or change rejection policy merely to obtain a proof. Repair work needs developer direction under AGENTS.md. |
| O6. Separate stable contract reasoning from the code connection | Keep reusable Lean results about $C_D$, $C_F$, $D_C$, and $N_\theta$ apart from the Elixir representation and any later Lynx correspondence work. | Can localize repairs caused by code or translation changes while retaining applicable abstract results. | Introduces an explicit connection layer that must itself be justified. A stable abstract proof cannot be reported as verification of changed code until that connection has been rechecked. |
| O7. Pin environments and plan upgrades | Record compatible Lean, Lynx, Elixir, Erlang/OTP, and dependency revisions; provide a reproducible proof-checking entry point and recheck affected artifacts on upgrades. | Can reduce unplanned environment variation and repeated setup diagnosis. | Pinning postpones some migration work rather than eliminating it. Upgrade review and proof repair still cost effort; cached results must not be mistaken for checks of changed sources or tools. |
| O8. Make the review artifact teach its own model | Pair the symbolic contract with a glossary, a caller-to-model map, and worked success and non-acceptance explanations from this scenario. | Can reduce the context a developer must reconstruct to review or maintain a proof. | Explanations also need maintenance. A readable summary must expose assumptions and exclusions, not conceal them or replace access to the checked statements. |

O1 and O2 offer different ways to organize initial coverage. O3 through O8 can
support either approach and need not be mutually exclusive. For example,
planning the whole scenario can be combined with AI-assisted proof construction,
reusable lemmas, and a pinned environment. Such a combination may require more
initial investment than O1 while avoiding repeated partial modeling; that
possibility needs evaluation rather than an automatic preference for less work
at the first step.

### Preserve Review and Proof Boundaries Under Automation

For O4, identify exactly which definitions are authoritative and which outputs
are derived. If the Lean contract is authoritative, the developer still reviews
its relationship to the existing caller and intended use. If a neutral contract
format is chosen instead, its translation into Lean creates another mapping
obligation. No built-in generator or automatic Elixir correspondence is assumed.

For O5, distinguish a proposed proof from a checked one. Tactics or AI may
construct proof terms, but checker acceptance applies to the stated theorem
under its recorded assumptions. It does not validate the intended policy or
justify an unnoticed change of statement. Record the proposed changes, checked
results, and review findings; do not treat automated proof search alone as a
cost reduction or a correctness result.

For O6, abstract properties and code correspondence should have separate
statuses. A Lean-only model can reduce immediate coupling to an evolving Elixir
implementation, but leaves correspondence work. Lynx can automate supported
program translation, but introduces translation and toolchain dependencies.
Keeping both layers makes the boundary explicit; it does not make maintaining
two representations free.

For O7, a failed recheck remains an investigation result. The response is to
establish whether a requirement, model, implementation, proof script, or tool
change caused it and report the findings before choosing a remedy. Changing
assumptions to absorb an upgrade silently would defeat the intended mitigation.

### How the Developer Could Compare the Options

Use representative changes to this same scenario, rather than unrelated small
proofs, when a later evaluation is authorized:

- Add a developer-reviewed non-acceptance category for data belonging to the
  wrong product. Observe which contract clauses, domain predicates, witnesses,
  proofs, and explanations need changes.
- Refine the distinction between a tagged operation error and an exception.
  Check whether shared composition results remain applicable and whether the
  caller-to-model mapping exposes the change.
- Change an Elixir representation without intending to change the contract,
  or upgrade a toolchain. Determine which abstract results remain applicable
  and what connection or proof artifacts must be rechecked.

For each comparison, record human learning and review time, authoring and repair
work, checker results, machine resources where relevant, and outstanding
obligations separately. Compare the same coverage and assumptions; a shorter
proof script or fewer completed obligations alone is not a measure of reduced
maintenance. The developer may prioritize maintainability, explanatory value,
or broader coverage over the lowest initial setup cost.

The next design choice is therefore how to organize knowledge, reuse,
automation, correspondence, and environment management, not simply how much
formal reasoning to omit. No option, combination, cost target, or evaluation
experiment is approved by this addition. Only the research document is extended;
no proof infrastructure, generated artifact pipeline, or source code is created.

Additional primary references for the available mechanisms:

- [Lean source files and modules](https://lean-lang.org/doc/reference/latest/Source-Files-and-Modules/) for organizing reusable definitions and proofs.
- [Lean tactic proofs](https://lean-lang.org/doc/reference/latest/Tactic-Proofs/) for proof construction and checking; this does not establish the effectiveness of AI assistance in this project.
- [Lean build tools and distribution](https://lean-lang.org/doc/reference/latest/Build-Tools-and-Distribution/) for dependency-aware builds and toolchain management. The earlier Lynx references remain relevant to translation and version coupling. These references describe mechanisms, not measured project-level cost savings.
