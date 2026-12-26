# Unavailable API Blocks Prototype Compilation

Reported: 2026-12-26

Status: Open.

## Context and Evidence

[Decision 0009](../decision/0009-start-with-compiler-only-prototype-checks.md)
introduces compiler-only checking for the prototype from
[A Scenario Must Include Discovery and Selection](0001-requirements-gaps-in-product-discovery-and-composition.md#a-scenario-must-include-discovery-and-selection).
The developer ran the documented procedure:

```sh
cd checks/prototypes
mix compile --force --warnings-as-errors
```

The compiler reported `Compiling 1 file (.ex)` and these two warnings:

```text
EndOfLifeDate.list_product_ids/0 is undefined (module EndOfLifeDate is not available or is yet to be defined)
EndOfLifeDate.fetch_and_parse/1 is undefined (module EndOfLifeDate is not available or is yet to be defined)
```

The calls occur in `docs/research/prototypes/lib/discovery_and_selection.ex`,
at lines 27 and 30 of the reported revision. Compilation failed because
warnings are treated as errors. This is an observed failure, not an example of
successful type checking or execution.

## Observed Problems and Consequences

| Problem | Evidence and consequence |
| --- | --- |
| The referenced module is unavailable to the checking project | `checks/prototypes/mix.exs` compiles only the proposal source directory and declares `deps: []`. It does not load the parent application. |
| The candidate functions are also absent from the parent source | `lib/end_of_life_date.ex` currently provides only the provisional `fetch/0` operation. Adding the parent as a dependency alone would not provide the two required functions. |
| The calling contract is unresolved | The functions' input/output contracts and the source of their definitions have not been established. The wrapper's broad `@spec run() :: {:ok, term()}` does not resolve those gaps. |
| A clean compilation result cannot yet be obtained | The selected proposal is reached by the compiler, but its unresolved calls prevent the strict check from succeeding. Type consistency across those calls and their intended implementations has not been established. |

The compiler can still report supported diagnostics within the selected source.
These warnings identify unavailable references; they do not demonstrate a
particular type mismatch in the intended API. Neither compiling the file nor
reporting the warnings executes its `run/0` function or retrieves EOL data.

## Requirements, Assumptions, and Proposed Follow-Up

The developer requested compiler type diagnostics and compilation checks for
the actual prototype. The assistant selected a dependency-free checking project
and explicitly expected these warnings in decision 0009 and the README.
That expectation explains the failure but does not resolve the missing API
boundary or establish useful type coverage across it.

The assistant subsequently suggested defining the candidate functions' types
and providing provisional definitions. This is a proposed follow-up, not an
accepted API contract or authorization to change the implementation. A stub
that merely makes compilation pass would not establish intended behavior.

## Open Questions and Resolution Criteria

1. Specify and review the inputs, outputs, error behavior, and data unit for
   discovery and combined retrieval/parsing, building on the open questions in
   [issue 0001](0001-requirements-gaps-in-product-discovery-and-composition.md).
2. Critically assess how the checking project should obtain those definitions,
   including the scope and limitations of proposal definitions or an application
   dependency. Record the selected arrangement separately.
3. After the relevant work is authorized, make the reviewed definitions
   available and rerun the documented command. Record the actual result and
   remaining limits of compiler type diagnostics; keep stub-only coverage
   distinct from checking an implementation.

This issue records the problem only. The prototype, checking configuration,
application source, README, and earlier decisions remain unchanged. Successful
compilation, when obtained, will not by itself complete usage validation or
verify live retrieval behavior.
