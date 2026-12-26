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

## Static Analysis

Run Dialyzer through Dialyxir after fetching the development dependencies:

```sh
mix dialyzer
```

## License

Copyright 2027 University of Kitakyushu.

Licensed under the [Apache License, Version 2.0](LICENSE).
