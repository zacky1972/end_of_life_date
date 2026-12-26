# Placement of Temporary Elixir Proposal Modules

Research date: 2026-12-26

Status: Research and a provisional recommendation for review.

## Scope

Investigate where to keep temporary modules for later exploration of
[the discovery and selection scenario](../issues/0001-requirements-gaps-in-product-discovery-and-composition.md#a-scenario-must-include-discovery-and-selection).
Following [decision 0006](../decision/0006-critically-evaluate-design-options.md),
critically assess placement options using consistent criteria.

This note investigates locations and their checking arrangements. It does not
compare API designs, evaluate the scenario's calling sequence, select function contracts, or implement a
prototype. Existing decisions, issues, and application source remain unchanged.

## Technical Findings

- Mix's default `elixirc_paths` is `["lib"]`. This project's `mix.exs` does not
  override it. A new prototype directory outside that path is not automatically
  part of the application's normal compilation. This depends on configuration,
  not a special isolation property of its directory name. [S1]
- A module can be defined in an `.exs` script. Elixir treats `.ex` and `.exs`
  as the same language; the extensions express compilation and scripting intent.
  Thus `.exs` can suit explicitly loaded proposal modules. [S2]
- A script can be run explicitly with `elixir path/to/proposal.exs`. For code
  requiring the project's application context, `mix run path/to/proposal.exs`
  is available, but normally compiles and starts the application and its
  dependencies. Placing a file elsewhere does not remove those execution
  effects when that command is used. [S2] [S3]
- The project's ExDoc `extras` pattern is `docs/**/*.md`, and paths under
  `docs/research/` belong to the Research group. Research Markdown is therefore
  published automatically; an adjacent `.exs` file is not included by that
  pattern. Generated documentation needs an explicit source-presentation plan
  if readers must also browse the prototype code. [S4]
- The current formatter inputs cover `mix.exs`, configuration, library, and
  test code. Scripts under a new research, examples, or prototypes directory
  would need explicit formatting paths or a later configuration change. [S5]
- The installed Dialyxir 1.4.9 collects BEAM files from the project's compile
  path by default. Merely placing an `.exs` script outside `lib/` does not add
  it to the current `mix dialyzer` analysis. A later validation setup would
  need to state how proposal modules are compiled and analyzed. [S6]

## Placement Options and Critical Assessment

The criteria are separation from application code, correspondence with research
records, discoverability, execution and checking effort, and maintenance cost.
The assessments below are project judgments based on the technical findings,
not official directory requirements imposed by Mix.

| Location | Useful properties | Drawbacks and assumptions |
| --- | --- | --- |
| `lib/` | Existing compilation and analysis can cover compiled proposal modules. | Treats unsettled code as application source and can expose it in the application module set. A separate namespace does not remove that coupling. Poor fit for preserving the current implementation during investigation. |
| `test/support/` | Can organize helpers once a concrete test strategy exists. | A proposal is not necessarily a test helper. Loading, compilation, and test-discovery rules need deliberate configuration; the directory name alone does not provide isolation. Test-file filtering must also be considered for the project's Elixir version. [S7] |
| `examples/proposals/` | Visibly separates proposal scripts from `lib/`; explicit execution is straightforward. | Readers may expect examples to demonstrate an already supported API. The proposal status and link to its research need to be clear. Current formatting, ExDoc, and Dialyzer settings would not automatically cover the scripts. |
| `prototypes/` | A dedicated top-level area makes experimental status visible and leaves room for a later independent prototype project. | Introduces another top-level convention and separates code from its research narrative. Commands, source links, and checking arrangements still need documentation. |
| `docs/research/prototypes/` | Keeps provisional code near its research record and outside the current application compilation path. Fits the present investigation stage. | Being under `docs/` does not make code render or execute through ExDoc. Scripts remain outside the current default formatting and analysis coverage. Duplicating their full contents in Markdown would create a maintenance burden. |

The test-directory concern is concrete for the required Elixir 1.21 release
candidate: its test task discovers potential `.ex` and `.exs` files and then
applies loading and ignoring filters. An arbitrary file under `test/` is not
automatically an inert scratch module. [S7]

## Provisional Recommendation

For this research stage, consider `docs/research/prototypes/` with `.exs` files.
For example, a future file could be named
`docs/research/prototypes/discovery_and_selection.exs`. It would hold module
definitions for investigation, not an alternative implementation loaded into
the normal application build.

The main reason is traceability: the code and the research explaining its
purpose remain close together. This does not solve execution, source rendering,
or analysis automatically. Those costs are the principal limitation of the
recommendation and must be addressed if executable prototypes are later requested.
If proposals grow into a substantial separately checked project, revisit whether
a dedicated `prototypes/` area is more appropriate.

Use distinct module names, such as a future
`EndOfLifeDate.Proposals.DiscoveryAndSelection`, to avoid redefining the existing
application module when a script is explicitly loaded. Give each prototype a
status and a link to its research record. Temporary should describe its
provisional design role, not imply that evidence can be discarded without a trace.

This is a placement recommendation, not an accepted implementation decision.
No prototype directory, module, loader, or build configuration is added here.

## Additional Investigation: Checking Prototype Modules

This section investigates compiler type diagnostics, Dialyzer, Credo, Lynx,
and formatting for code under `docs/research/prototypes/`. The configuration
and command examples are proposals for a future setup, not changes applied to
this repository. No prototype files or checking harness have been created.

### Required Coverage and Prerequisites

| Check | Input and proposed invocation | Scope and limitation |
| --- | --- | --- |
| Compiler type diagnostics | Compile the selected proposal modules with `mix compile --force --warnings-as-errors`. | Runs the selected compiler version's diagnostics; does not establish complete specification correctness. [S1] [S8] |
| Dialyzer | Analyze the proposal BEAM files using `mix dialyzer`, with their compile path included. | Loading a script into memory does not automatically put it among Dialyxir's file-based analysis targets. [S6] |
| Credo | Select proposal sources in a named configuration and run `mix credo --config-name prototypes --strict`. | Source-level linting and maintainability checks complement, rather than replace, compilation and type analysis. [S9] [S10] |
| Lynx | Define laws using `Lynx.Case`, then run `mix test --only laws` in an environment with Lynx available. | Requires explicit laws, proofs, translation support, and a matching Lean toolchain; a directory scan alone is not verification. [S11] [S12] |
| Formatting | Run `mix format --check-formatted` with explicit proposal paths or a registered formatter configuration. | Formatting checks source presentation, not behavior or types. [S5] |

The parent project currently declares Dialyxir, but not Credo or Lynx.
A future checking project or environment must declare compatible dependencies
for its selected tools. Pin their versions, the Elixir/Erlang versions, and
the Lean toolchain used by the selected Lynx release or revision. Lynx's checked
documentation requires Elan and `lake`; consult that dependency's own
`lean-toolchain` rather than assuming the current upstream branch matches a
different published release. [S11] [S14]

### Ways to Supply Compiled Modules

#### Script-oriented checking

Keep `.exs` sketches and use explicit loading or compilation for each tool.
For example, once a suitable module file exists, a separate BEAM output directory
could be populated with:

```sh
elixirc --warnings-as-errors -o _build/prototype_beam docs/research/prototypes/discovery_and_selection.exs
```

Dependencies must be available to that compilation. This command compiles the
file, including top-level expressions and macros; it is not merely a syntax scan.
Avoid mixing module definitions with automatic network calls or example runners.

Dialyxir can select that directory through its `:paths` option. For a dedicated
prototype-only analysis, a future project option could be:

```elixir
[dialyzer: [paths: ["_build/prototype_beam"]]]
```

This overrides the default target paths; it does not add the normal application
targets automatically. Dependencies still need an appropriate PLT. Record exactly
which BEAM files were analyzed. [S6]

Lynx additionally supports modules compiled in memory. Its `Lynx.Recorder`
captures bytecode and debug information when used in a module and when the Lynx
application is running. It can support script-based laws, but does not produce
Dialyzer's file targets. Merely requiring an arbitrary script before arranging
recording is insufficient. [S13]

This route preserves the original scripting style, but needs several loading,
dependency, and artifact-handling conventions. Separate tool invocations can
accidentally inspect different module versions.

#### A dedicated environment in the parent project

Another future arrangement is an environment-specific `elixirc_paths` that adds
`docs/research/prototypes/lib/` to the ordinary source paths. Use `.ex` files for
modules selected by the Mix compiler, with `.exs` files reserved for drivers or
tests. Run compilation and Dialyzer in that same environment. [S1] [S16]

This reuses the parent's dependency graph, but changes its build configuration.
A new environment such as `:prototype` also needs dependency `:only` settings
to make the intended tools available; the current Dialyxir dependency is limited
to `:dev` and `:test`. Including proposal sources in every environment would
weaken their separation from the application.

#### A separate checking project

Keep proposal source under `docs/research/prototypes/`, but give an independent
Mix project explicit source and test paths. A possible harness location is
`checks/prototypes/`; this path is only a proposal. From its `mix.exs`, the
relevant options could be:

```elixir
[
  elixirc_paths: [Path.expand("../../docs/research/prototypes/lib", __DIR__)],
  test_paths: [Path.expand("../../docs/research/prototypes/test", __DIR__)]
]
```

That arrangement uses compiled `.ex` proposal modules and `.exs` law/test files,
with a `test_helper.exs` in the selected test directory. The checking project
needs its own dependencies and lockfile. Its default `_build/` and `deps/`
remain outside the research document tree. [S1] [S7] [S15]

After that setup exists, commands from its directory could be:

```sh
MIX_ENV=test mix deps.get
MIX_ENV=test mix compile --force --warnings-as-errors
MIX_ENV=test mix dialyzer
MIX_ENV=test mix credo --config-name prototypes --strict
MIX_ENV=test mix test --only laws
```

These commands assume the dependencies, named Credo configuration, tests, and
laws described here have been supplied. They are not commands that currently
check nonexistent prototype modules.

Putting the checking project itself inside `docs/research/prototypes/` is also
possible, but its default `deps/` would put dependency Markdown beneath the
parent's broad `docs/**/*.md` pattern. That can pull unrelated pages into ExDoc
and cause page-name collisions. Generated files need deliberate exclusion or
relocation. Locating the harness outside `docs/` avoids that interaction while
keeping the proposal modules at the requested location.

### Credo Source Selection

For the proposed harness at `checks/prototypes/`, a future `.credo.exs` could
select the external proposal sources explicitly:

```elixir
%{
  configs: [
    %{
      name: "prototypes",
      files: %{
        included: [Path.expand("../../docs/research/prototypes/**/*.{ex,exs}", __DIR__)],
        excluded: []
      }
    }
  ]
}
```

Run its named configuration with `--strict`. Review enabled checks and confirm
which files were selected. A dependency declaration alone does not include an
arbitrary research directory in linting. [S9] [S10]

### Lynx Laws and the Verification Boundary

Put proposed law tests in the selected proposal test directory and use
`Lynx.Case` alongside ExUnit. State input assumptions and postconditions, then
provide proofs for the actual compiled proposal functions and their dependencies.
File-backed modules need debug information; in-memory modules need the recorder
arrangement above. [S11] [S12] [S13]

Begin with supplied-data transformations whose dependencies Lynx can translate.
The upstream project explicitly excludes verification of external network and
port I/O. Live HTTP retrieval and the accuracy of endoflife.date are therefore
outside such proofs. Unsupported translation or missing laws must be reported
as incomplete coverage, not a successful check. Use the consumer-facing law
test workflow; aliases such as `mix test.lean` in Lynx's own repository are not
automatically added to this project. [S11]

### Adding Formatter Coverage

Once proposal files exist, the root project can check them explicitly:

```sh
mix format --check-formatted "docs/research/prototypes/**/*.{ex,exs}"
```

For persistent root coverage, add that pattern to the existing formatter's
`:inputs`. Alternatively, register a child formatter through `:subdirectories`
and supply `docs/research/prototypes/.formatter.exs`:

```elixir
[
  inputs: ["{mix,.formatter}.exs", "{config,lib,test}/**/*.{ex,exs}"],
  subdirectories: ["docs/research/prototypes"]
]
```

The child configuration could use:

```elixir
[
  inputs: ["{mix,.formatter}.exs", "**/*.{ex,exs}"]
]
```

Child settings are not inherited. With this alternative, keep the parent's
`:inputs` from also selecting those child files. Root invocation does not
automatically descend into an unregistered child formatter. [S5]

### Critical Comparison of Checking Arrangements

The criteria are coverage consistency, isolation, reproducibility, and maintenance
cost. The assessments are project judgments, not tool guarantees.

| Arrangement | Strengths | Limitations and costs |
| --- | --- | --- |
| Scripts with explicit per-tool handling | Preserves lightweight sketches; Credo and formatting can select source directly; Lynx supports recorded in-memory modules. | Dialyzer still needs BEAM targets. Loading order, dependencies, recording, and tool-specific commands can drift. Reproducible coverage needs additional orchestration. |
| Parent project with a dedicated environment | Reuses dependencies and standard compilation; one environment can align compiled targets. | Requires parent configuration changes and correct dependency scoping. Proposal modules become part of that environment's application build. |
| Checking project nested inside the research directory | Self-contained configuration near the modules and report. | Duplicate dependency management, and default dependency/generated directories can contaminate the parent's Markdown discovery. |
| Checking project outside `docs/`, compiling proposal sources by explicit paths | Separates checking dependencies and artifacts from the parent application and ExDoc source tree; supports standard compiled-module workflows. | Adds a project and lockfile to maintain. Root checking commands do not automatically cover it; relative paths and explicit invocation must remain documented. |

For repeated use of all five checks, the last arrangement is the provisional
preference. The earlier `.exs` recommendation remains useful for sketches, but
compiled `.ex` proposal modules with `.exs` drivers and laws make coverage easier
to align across the requested tools. This is a refinement prompted by the added
checking requirements, not an implemented placement or build decision.

For formatting alone, an explicit path is simplest for occasional checks;
adding an input pattern supports a shared policy; a registered child formatter
supports a separate policy at the cost of extra configuration. Do not use both
persistent approaches for the same files without resolving overlapping selection.

Record tool versions, selected source/BEAM files, and laws actually checked.
A zero-file or zero-law run is not evidence that prototypes were checked.
This investigation used documentation and source inspection. Credo and Lynx were
not installed, and no prototype-specific check was run. The parent project's existing
checks do not establish coverage of future proposal modules.

## Questions Before Creating Modules

- Should the first modules run independently, or use the project's dependencies through Mix?
- Which checking arrangement and version pins should implement the checks above, and how should coverage be reported?
- Should generated documentation show source excerpts, provide source links, or expose the whole script?

These questions concern managing future proposal modules. Evaluation of the
discovery and selection API itself remains a separate task.

## Sources

Consulted on 2026-12-26. Project observations refer to the current `mix.exs`,
`.formatter.exs`, and installed dependency configuration. They are not guarantees
for a future configuration.

- [S1]: Mix, compiler configuration and default source paths.
- [S2]: Elixir, module definitions and scripting.
- [S3]: Mix, explicit script execution in the application context.
- [S4]: ExDoc, additional pages and grouping configuration.
- [S5]: Mix, formatter input paths.
- [S6]: Dialyxir 1.4.9, BEAM collection and default analysis paths.
- [S7]: Elixir 1.21.0-rc.0, test discovery, loading, and ignoring configuration.
- [S8]: Elixir, gradual compiler type checking and its version-dependent scope.
- [S9]: Credo, file selection and named configuration.
- [S10]: Credo, command-line controls.
- [S11]: Lynx, consumer setup, laws, toolchain requirements, and I/O limitations.
- [S12]: Lynx, translation and verification of compiled modules.
- [S13]: Lynx.Recorder, bytecode capture for scripts and tests.
- [S14]: Lynx, upstream Lean toolchain selection.
- [S15]: Mix.Project, project configuration and dependency paths.
- [S16]: Elixir 1.21.0-rc.0, compiler source selection and diagnostics.

[S1]: https://mix.hexdocs.pm/Mix.Tasks.Compile.Elixir.html
[S2]: https://elixir.hexdocs.pm/modules-and-functions.html#scripting
[S3]: https://mix.hexdocs.pm/Mix.Tasks.Run.html
[S4]: https://ex-doc.hexdocs.pm/ExDoc.html
[S5]: https://mix.hexdocs.pm/Mix.Tasks.Format.html
[S6]: https://github.com/jeremyjh/dialyxir/blob/1.4.9/lib/dialyxir/project.ex
[S7]: https://github.com/elixir-lang/elixir/blob/v1.21.0-rc.0/lib/mix/lib/mix/tasks/test.ex
[S8]: https://elixir.hexdocs.pm/gradual-set-theoretic-types.html
[S9]: https://credo.hexdocs.pm/config_file.html
[S10]: https://credo.hexdocs.pm/cli_switches.html
[S11]: https://github.com/josevalim/lynx/blob/main/README.md
[S12]: https://github.com/josevalim/lynx/blob/main/lib/lynx.ex
[S13]: https://github.com/josevalim/lynx/blob/main/lib/lynx/recorder.ex
[S14]: https://github.com/josevalim/lynx/blob/main/lean-toolchain
[S15]: https://mix.hexdocs.pm/Mix.Project.html
[S16]: https://github.com/elixir-lang/elixir/blob/v1.21.0-rc.0/lib/mix/lib/mix/tasks/compile.elixir.ex
