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
