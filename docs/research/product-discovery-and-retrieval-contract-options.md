# Contract Options for Product Discovery and Retrieval

Date: 2026-12-27

Status: Research and proposals for developer review. No API representation,
provider abstraction, or error contract is selected by this note.

## Scope and Starting Point

Review `list_product_ids/0` and `fetch_and_parse/1` following AGENTS.md. Compare
usability, assumptions, caller effort, failure behavior, runtime cost, and
maintenance cost before implementing their contracts.

The [MissingSig invocation record](missing-sig-discovery-and-selection-stub-report.md)
contains these fixed-report candidates:

```elixir
@spec list_product_ids() :: {:ok, Enumerable.t()}
@spec fetch_and_parse(binary()) :: {:ok, term()}
```

The current MissingSig implementation is a stub. Its report does not establish
an inference result or select the public contracts. A collection of product
IDs, a single product, and an upstream response envelope must be distinguished
when refining these broad candidates.

The developer raised three specific concerns:

1. How useful is preserving order when discovery returns `[String.t()]`?
2. What is the cost of converting that list to `MapSet.t(String.t())`?
3. How compatible would retrieval results be with information from sites other
   than endoflife.date, from an application's perspective?

## Upstream Facts and Library Choices

The inspected upstream API v1 schema provides product summaries at `/products`
and one product, including release information, at `/products/{product}`.
Summary records include a `name` field usable as a source-local product ID.
The responses also contain envelope metadata. The inspected product-list
schema does not specify a public ordering guarantee. [S1]

These facts do not choose the library's collection type or common data model.
The [retrieval and normalization decision](../decision/0001-separate-retrieval-and-normalization.md)
requires independent retrieval and conversion operations plus their composition.
The [requirements issue](../issues/0001-requirements-gaps-in-product-discovery-and-composition.md)
still leaves returned data units and error behavior open.

## Discovery: Does Order Have Meaning?

A product-ID catalogue has set-like semantics unless a use case requires a
meaningful order. A JSON array has a position for each item, but its position
need not represent ranking, chronology, or a library guarantee.

Preserving source order can help reproduce a response during investigation.
Sorting can help a user browse a selection menu or produce deterministic text.
Those are different requirements: preserving source order does not guarantee
stable display order, and sorting changes the source order.
If source-order reproducibility is needed, the independent raw-retrieval
boundary can preserve the original response without imposing that order on
the normalized ID collection.

For the current `"elixir" in product_ids` check, order has no effect on the
answer. Without an ordering requirement, retaining it is not by itself a
strong reason to prefer a list. This conclusion concerns product discovery;
release histories may have separate ordering requirements.

| Return representation | Usability and caller effort | Assumptions and costs |
| --- | --- | --- |
| `[String.t()]` | Easy to inspect, display, and serialize; familiar list operations. | Order is visible even if semantically unspecified. Membership can traverse the list. Clients needing sets must convert. |
| `MapSet.t(String.t())` | Expresses unique IDs and supports membership and set operations directly. | No ordering contract. Display and serialization need an explicit policy. Set construction still costs work inside the library. |
| `Enumerable.t()` without a concrete representation contract | Preserves implementation freedom and permits the current generic membership expression. | Leaves representation and evaluation behavior unclear. The typespec alias alone does not enforce enumerability. |
| Product summaries containing IDs and display names | Helps a person select an unfamiliar product. | Changes the meaning of `list_product_ids`; the current ID-membership example would need revision. |

A list can still be appropriate when sequential consumption or serialization
dominates. A set is a stronger candidate when order is irrelevant and callers
primarily check membership or compare catalogues. Neither choice is established
as faster for this application by the available evidence.

The name `list_product_ids/0` may itself suggest a list to Elixir callers.
If a MapSet is adopted, review retaining that name versus `product_ids/0` or
`product_id_set/0`; no naming change is selected here.

Duplicate handling is a separate contract. `MapSet.new/1` removes duplicates;
this must not silently conceal malformed product records if the intended
policy is to diagnose them. An empty valid catalogue can yield an empty
collection, while invalid records should not silently become an empty success.

## Cost of List-to-Set Conversion

Let `n` be the input length, `u` the number of distinct IDs, and `q` the number
of subsequent membership queries. The following estimates assume bounded ID
length and ordinary comparison/hash costs.

The inspected Elixir 1.21.0-rc.0 implementation sends `MapSet.new(list)` through
`Enum.to_list/1` and `:sets.from_list(..., version: 2)`. [S2, S3]
In OTP 28.5.0.11, that set constructor uses `maps:from_keys/2`. Its large-map path
constructs temporary entries and calls a builder that sorts and compacts them
using `erts_qsort` before building the map. [S4, S5]

Consequently, it would be misleading to promise a universally linear `O(n)`
conversion merely because the result is hash-based. For this inspected
sorting-based construction path, `O(n log n)` is a useful typical comparison-sort
estimate. It is an implementation-based estimate, not a proved worst-case bound
for every input or a public guarantee of `MapSet.new/1`.

| Work | Planning estimate and qualification |
| --- | --- |
| Visit the input and prepare entries | At least linear in `n`; the input must be examined. |
| Build the set on the inspected large-map path | Typical sorting-based estimate `O(n log n)`, including preparation. Small collections use a different path. |
| Membership in a list | Worst case linear in `n` per query. |
| Membership in a MapSet | Logarithmic in `u` in the documented map-based model; not a blanket constant-time guarantee. [S2] |
| Retained set storage | Proportional to `u`, with representation overhead. |
| Temporary conversion storage | Proportional to `n` on the inspected large-map path, even when many input IDs are duplicates. |

The input list remains live while it is still referenced. Conversion does not
replace it in place, so keeping both representations retains both structures.

For a single lookup, converting a list solely for that lookup can add unnecessary
work. For repeated lookups, compare roughly `q * n` list-search work with a
one-time construction cost plus `q * log(u)` set-search work. The practical
crossover depends on catalogue size, query distribution, allocation, and runtime
constants; no crossover or timing result has been measured here.
This comparison assumes that the same fetched collection is reused for the
queries; fetching a new catalogue for every query is a different workload.

If ID lengths grow, hashing and equality costs also depend on their contents.
The inspected source revisions match the Elixir 1.21.0-rc.0 and OTP 28.5.0.11
builds used for the earlier MissingSig invocation. Only the relevant construction
paths were inspected. No benchmark or complete complexity proof was performed.
Source revisions are recorded below.

Returning a MapSet would move construction into the library rather than remove
it. Callers needing a sorted display could use `Enum.sort(product_ids)`, paying
for sorting when that use case needs it instead of making source order part of
the discovery contract.

## Retrieval: Compatibility from the Application's Perspective

The returned unit should be one selected product, but its representation and
meaning require further review. Returning a decoded map is not enough to make
different information sources interchangeable.

| Return model | Application compatibility and effort | Runtime and maintenance trade-offs |
| --- | --- | --- |
| Full upstream response envelope | Preserves metadata, but applications depend on provider keys and nesting. | Small transformation burden; provider changes reach callers. |
| Upstream product object only | Removes envelope handling, but still exposes provider vocabulary and semantics. | Simple projection; metadata needs a separate preservation policy. |
| Library-defined common map | Applications use stable, documented keys and meanings. | Requires adapters, validation, and versioned conversion rules. A map alone does not supply those rules. |
| Library-defined common struct | Gives the common model an explicit Elixir identity and fields. | Requires the same semantic work as a common map, plus evolution of the struct contract. |
| Common model with a separate provenance/raw-data escape hatch | Supports ordinary portable use and specialist access to source evidence. | More data and API surface; applications using raw fields remain provider-dependent. |

The existing common-representation goal favors a library-defined model. Whether
it is a map or a struct is secondary to agreeing on field meanings, missing-data
behavior, and identity. A struct does not automatically make sources compatible.

Compatibility needs at least these boundaries:

- **Product identity:** the same source-local string need not identify the same
  product elsewhere. Source IDs and aliases need an explicit mapping policy;
  display-name matching is insufficient evidence of equivalence.
- **Release identity:** providers may group or label releases differently.
  Equal-looking version strings do not establish equal support scope.
- **Lifecycle semantics:** general support, security support, paid extensions,
  and an announced end date may describe different claims. Preserve unknown,
  unavailable, and not-applicable information rather than inventing dates or
  merging all states into one boolean.
- **Provenance and time:** retain enough information to distinguish providers,
  their identifiers, retrieval time, and source publication time when available.
  Conflicting claims require a policy rather than an unrecorded overwrite.
- **Failures and coverage:** a source not covering a product does not prove that
  the product does not exist. Applications need usable failure categories and
  enough source context to decide whether fallback is appropriate.

| Provider-selection approach | Benefit | Cost or unresolved requirement |
| --- | --- | --- |
| Hard-code endoflife.date | Keeps the first implementation small. | Does not deliver interchangeability with other sites. |
| Configure one provider behind the current arities | Can preserve `list_product_ids/0` and `fetch_and_parse/1`. | Both calls need compatible provider/ID semantics. A configuration change between them can invalidate a source-local ID. |
| Add explicit source/context selection later | Supports simultaneous providers and makes context visible. | Adds API choices beyond the current arities; normalization and ID mapping are still needed. |
| Maintain provider-independent product IDs | Can keep application requests stable across providers. | Requires a maintained identity registry and evidence for mappings; coverage gaps and renamed products remain. |

Provider selection is not decided here. In particular, output normalization
alone cannot make `fetch_and_parse("elixir")` portable if the input identifier
is meaningful only to one provider. No second-provider integration or identity
mapping has been demonstrated by this research.

## Inputs, Failures, and Composition

A proposed input contract is a nonempty, valid UTF-8 product-ID string, treated
as an identifier rather than silently trimmed or lowercased. `String.t()` alone
does not express all these conditions. A more restrictive identifier grammar
or acceptance of aliases needs separate evidence and review.

Use tagged error results as the leading proposal for expected operational
failures. Raising for every missing product or network failure would require
exception handling for normal acquisition outcomes. Exact error types remain
open, but input errors, source coverage/not-found results, transport failures,
other HTTP failures, invalid JSON, and invalid response structure should remain
distinguishable.

The upstream schema notes that a 404 body can be HTML and that 301 redirects
must be followed. [S1] Classify the HTTP outcome before parsing a successful
body, so a missing product is not misreported as malformed JSON.

Keep retrieval and conversion independently usable. The combined operation
should use those same operations and should not convert a failed retrieval.
Conversion into a common model is more than JSON decoding; its responsibility
must be explicit even if the provisional combined name remains
`fetch_and_parse/1`.

## Usage Examples for Validation

The following examples describe proposed usage. They are not executable
doctests, observed EOL retrievals, or implemented contracts.

When the product ID is already known, allow direct acquisition:

```elixir
EndOfLifeDate.fetch_and_parse("elixir")
```

Do not require a full discovery request internally before every product request.
It adds communication and cannot guarantee that a later request will succeed.
Discovery is useful when a caller needs to find or present available choices.

If the MapSet option is adopted, one review example is:

```elixir
with {:ok, product_ids} <- EndOfLifeDate.list_product_ids(),
     true <- MapSet.member?(product_ids, "elixir"),
     {:ok, product} <- EndOfLifeDate.fetch_and_parse("elixir") do
  {:ok, product}
else
  false -> {:error, {:not_listed, "elixir"}}
  {:error, reason} -> {:error, reason}
end
```

The selected ID is fixed for this example; a real selection UI remains a caller
responsibility. The `not_listed` result is created by this caller for the
discovery snapshot. It differs from a later acquisition failure. The existing
generic `"elixir" in product_ids` expression is also compatible with a MapSet.
Successful discovery does not make the two requests an atomic snapshot.

## Leading Proposals and Remaining Validation

Reconsider the earlier list preference: if product discovery has no meaningful
ordering requirement, a MapSet is the leading semantic candidate. A list
remains a reasonable alternative when sequential consumption or serialization
is the dominant requirement. Performance alone has not selected either option.

For retrieval, favor a common product model with provider-specific adapters and
explicit provenance, consistent with the earlier normalization decision. Define
that model using real information requirements before committing to fields or
claiming cross-source compatibility.

An illustrative typespec skeleton for this leading proposal is:

```elixir
@type product_id :: String.t()

@spec list_product_ids() ::
        {:ok, MapSet.t(product_id())} | {:error, error()}

@spec fetch_and_parse(product_id()) ::
        {:ok, product()} | {:error, error()}
```

Here `product()` and `error()` name domain and error types whose detailed
definitions are still open. This is a review example, not a declaration added
to the library or a claim that these typespecs capture every input constraint.

Before implementation, review examples covering an empty catalogue, duplicate
or malformed IDs, an absent selection, a known ID without prior discovery,
and a product disappearing after discovery. Also review missing lifecycle
information and equivalent, conflicting, or unmappable records from two sources.
The same application-facing operations should remain meaningful for supported
normalized records; unsupported equivalence must be visible rather than guessed.

The public return representation, ordering/duplicate policy, detailed product
and error types, provider selection, and identity mappings remain open. This
research does not revise the existing prototype, implement the domain functions,
change an earlier decision, or close a requirements issue.

## ReductionBounds Investigation and Issue Report

Added: 2026-12-27.

The developer requested investigation with ReductionBounds and an issue report
identifying where analysis stops. The probe used ReductionBounds 0.3.0 at
`59fcf3c5776b0cc97a203a9c11f8546ff9d6a3c1`, Lynx 0.2.0, and the Elixir/OTP
versions above. Unchanged Elixir/Erlang front-end modules were compiled for
the probe; Lake/Lean was not run. No mock or replacement cost was supplied.

All four targets had recoverable Core. The observed boundaries were:

| Target | Observed boundary |
| --- | --- |
| `MapSet.new/1` | The struct front end retains the actual collection-construction branch as `opaque_cost` named `fallback:0`. The narrower list-bound API returns `unsupported_list_shape`. |
| A wrapper calling `MapSet.new/1` | Public struct-bound inference rejects the remote call as `unsupported_core`. |
| `:sets.from_list/1` | Public struct-bound inference rejects the call to `:maps.from_keys/2` as `unsupported_core`. |
| `:maps.from_keys/2` | Recovered Core contains an `:erlang.nif_error(:undef)` stub, not the native C implementation; public struct-bound inference rejects that call. |

The direct MapSet result is an unverified candidate, not a checked theorem.
The other public struct-bound calls rejected their targets before verification.
These findings do not establish an input-size bound, concrete reductions, or
wall-clock timing. They identify separate remote-call, opaque-cost, and native
operation boundaries for follow-up in ReductionBounds.

The GitHub integration's issue-creation attempt on 2026-12-27 returned HTTP 403,
`Resource not accessible by integration`. That attempt did not create an issue.
The supplied `report_reduction_bounds_mapset_issue.sh` fallback checks for an
identical existing report, creates one if needed, then records its URL below
only after verifying the issue through `gh`.

<!-- reduction-bounds-mapset-issue:start -->
Issue status: Published.

Report: [ReductionBounds #44](https://github.com/zacky1972/reduction_bounds/issues/44).

Issue creation timestamp (GitHub): `2026-12-27T06:02:35Z`.

Local record updated: `2026-12-27T15:02:36+09:00`.
<!-- reduction-bounds-mapset-issue:end -->

No ReductionBounds implementation change or assumed callee cost was adopted.

## Sources and Inspection Scope

- [S1: Upstream API v1 schema](https://github.com/endoflife-date/endoflife.date/blob/master/api_v1/openapi.yml), inspected file blob `083b35831ec256774a83120e0011df54e29ce759`.
- [S2: MapSet documentation](https://elixir.hexdocs.pm/MapSet.html), displayed version 1.20.2 during this review.
- [S3: Elixir 1.21.0-rc.0 MapSet source](https://github.com/elixir-lang/elixir/blob/81a9e093662e21d5b8a7addf4f7a2764a5baaa90/lib/elixir/lib/map_set.ex), especially `new/1` and `member?/2`.
- [S4: OTP 28.5.0.11 set construction](https://github.com/erlang/otp/blob/4935b083eeba672cd6c6787483f2e5fb287f4cb1/lib/stdlib/src/sets.erl), especially `from_list/1,2`.
- [S5: OTP 28.5.0.11 map construction](https://github.com/erlang/otp/blob/4935b083eeba672cd6c6787483f2e5fb287f4cb1/erts/emulator/beam/erl_map.c), especially `maps_from_keys_2_helper`, `hashmap_from_validated_list`, and `hashmap_from_unsorted_array`.
