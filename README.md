# EndOfLifeDate

This Elixir library is being developed to work with end-of-life (EOL) and
support lifecycle information. The planned interface of the `EndOfLifeDate`
module provides independent functions for retrieving source data and converting
supplied data into a common representation, together with a convenience
function that combines both operations.

See the [decision record](docs/decision/0001-separate-retrieval-and-normalization.md)
for the agreed operation boundaries and their rationale.

## Documentation

```sh
mix deps.get
mix docs --warnings-as-errors
```

Open `doc/index.html` to read the generated documentation.

The sidebar keeps decision and issue records in ascending filename-number order
and displays their numbers. Research notes follow the creation order registered
in `research_order` in `mix.exs`; append a new research note there when adding it.
Unregistered Markdown pages are still included after the registered pages in
their group, in filename order. The issue-recording policy appears before the
numbered issues. Page URLs are unchanged.

## Static Analysis

Run Dialyzer through Dialyxir after fetching the development dependencies:

```sh
mix dialyzer
```

## Prototype Compiler Checks

Use Elixir satisfying the project's `~> 1.21-rc` requirement and a compatible
Erlang/OTP installation. From the repository root, run:

```sh
cd checks/prototypes
mix compile --force --warnings-as-errors
```

This independent Mix project compiles `.ex` modules under
`docs/research/prototypes/lib/`, including the discovery and selection example.
It has no dependencies, so `mix deps.get` is unnecessary. Generated files stay
in `checks/prototypes/_build/`. The root project's `mix compile` does not run
these prototype checks.

Compilation runs the selected Elixir compiler's built-in type diagnostics and
compilation checks. Warnings cause a nonzero exit status. A clean result covers
only the diagnostics supported by that compiler; it does not establish that
the implementation conforms to its specification or that retrieval succeeds.
The command does not invoke the example's `run/0` function.

**Current expected result:** compilation fails with warnings for the calls to
`EndOfLifeDate.list_product_ids()` and `EndOfLifeDate.fetch_and_parse(product_id)`.
The candidate functions are not implemented, and this checking project does
not load the parent application. These are outstanding interface/dependency
gaps, not a successful check. No stubs or warning suppressions are provided.

After modifying a proposal, rerun the same command from `checks/prototypes/`.
This setup includes only compiler checks; it does not run Dialyzer, Credo,
Lynx, ExUnit, or formatting checks. See the
[compiler-only checking decision](docs/decision/0009-start-with-compiler-only-prototype-checks.md)
for the scope and rationale.

## License

Copyright 2027 University of Kitakyushu.

Licensed under the [Apache License, Version 2.0](LICENSE).
