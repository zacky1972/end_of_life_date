# Separate Retrieval from Normalization

Date: 2026-12-26

Status: Accepted; implementation is planned.

## Context

This Elixir library will work with EOL and support lifecycle information.
An information source, such as [endoflife.date](https://endoflife.date/), can
provide that information in its own format. Callers may also already have
retrieved data that they want to convert into a common representation.

In this record, `EndOfLifeDate` refers to the Elixir module, and
`endoflife.date` refers to the external information service.

## Decision

Provide two independent functions and one convenience function:

| Provisional name | Responsibility |
| --- | --- |
| `fetch_raw` | Retrieve data from an information source and return it in its source representation. |
| `normalize` | Convert supplied source data into a common representation without external I/O. |
| `fetch` | Retrieve source data and normalize it by composing the two independent operations. |

The convenience function uses the same retrieval and normalization operations
that callers can use separately.

## Rationale and Consequences

- Callers can retrieve data without immediately converting it, or normalize data
  they already have.
- Normalization examples and tests can use supplied data without depending on a
  live information source. Its conversion rules can also be a separate target
  for formal verification.
- The convenience function gives callers a direct route from an information
  source to the common representation while keeping the operation boundaries
  explicit.

The function names above are provisional. Refine the source selection, common
representation, arguments, return values, and error behavior through subsequent
specifications and usage examples.
