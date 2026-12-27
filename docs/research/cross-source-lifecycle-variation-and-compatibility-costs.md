# Cross-Source Lifecycle Variation and Compatibility Costs

Date: 2026-12-27

Status: Research and design options for developer review. No common schema,
provider implementation, or map-versus-struct decision is selected here.

Related investigations separately consider
[the application value of semantic distinctions](application-value-of-lifecycle-semantic-distinctions.md)
and [Elixir LLM libraries](elixir-local-llm-and-api-library-options.md).

## Purpose and Method

Extend the [contract-options research](product-discovery-and-retrieval-contract-options.md)
by examining information published outside endoflife.date. Assess the work
required to keep `fetch_and_parse/1` useful to an application when supported
information sources differ. The [MapSet decision](../decision/0013-adopt-mapset-for-product-id-discovery.md)
settles the discovery collection; it does not settle this product model.

Inspect official Node.js, Python, PostgreSQL, Canonical, Microsoft, and Red Hat
publications. This is a purposive sample of contrasting lifecycle models, not
an exhaustive survey or a working integration with six providers. These sites
publish overlapping kinds of lifecycle information, not identical catalogues.

Observed source facts below have source references. Mapping requirements,
effort ratings, examples of a common representation, and recommendations are
project analysis. No adapter was implemented or timed, no live retrieval
scenario was executed, and no person-day estimate or maintenance frequency
has been measured.

## Baseline: endoflife.date API v1

The inspected OpenAPI document identifies API version 1.2.1. It describes
product summaries and individual products with release cycles. Release fields
include `releaseDate`, `isLts`, `ltsFrom`, `isEol`, `eolFrom`, `isMaintained`,
and optional active/extended-support fields. Omission and null have documented,
field-specific meanings: for example, `isEoes` can be absent for a product
without that phase or null for an ineligible release. `isMaintained` can include
extended support. The compatibility guidance allows added fields and enumeration
values and requires following renames through redirects. [S1]

Consequently, even the first adapter needs more than renaming `eolFrom` to
`eol_date`. A boolean about some remaining support does not establish that a
particular installation receives security updates under its entitlement.

## Variations Observed Outside endoflife.date

| Official publication | Observed information and delivery form | Consequence for a common model |
| --- | --- | --- |
| Node.js Release Working Group | A JSON object keyed by release line, with dates such as `start`, `lts`, `maintenance`, and `end`; not every entry has every key. The policy distinguishes release phases and says dates can change. [S2, S3] | Represent release-line identity and phase transitions; preserve absent milestones and scheduled changes. Do not require all releases to have an LTS phase. |
| Python Developer's Guide | A branch table with phase/status, first release, EOL, and schedule links. Some EOL entries have month precision; scheduled dates are distinguished. Security-phase releases are source-only. [S4] | Preserve precision and planning status. Security fixes and availability of binary releases are different capabilities. |
| PostgreSQL versioning policy | An HTML table of major versions, current minor, support status, first release, and final release; a five-year major-version policy. Older major versions use two numeric components. [S5] | Separate the supported release line from the latest patch. Do not universally identify a major release by its first numeric component. |
| Canonical Ubuntu lifecycle and ESM pages | Standard, Pro, and Legacy coverage; scope differs across repositories and architectures. Tables include month-level endpoints and explicit not-applicable entries. Pro can be available through free as well as paid subscriptions. [S6, S7] | Model entitlement and coverage scope without equating subscription with payment. A single operating-system EOL date loses relevant distinctions. |
| Microsoft lifecycle pages | Terms distinguish servicing, assistance, end of support, and retirement. Windows 11 has edition-dependent servicing windows; a product can be in support while individual versions have endpoints. Product dates carry a stated time-zone context. [S8, S9, S10] | Identify edition and release, retain temporal context, and distinguish product status from release status. Fixed-policy terminology is not automatically a Windows 11 phase model. |
| Red Hat lifecycle and Application Streams pages | Major/minor-release coverage, conditional extended offerings, and streams with separate lifecycles. Rolling and dependent streams have special conditions. The current lifecycle page describes ELCP and transitions from legacy offerings. [S11, S12] | Scope claims to distribution, release, component, and offering. Maintain policy versions rather than a timeless list of extension labels. |

The public pages were readable during this investigation. Only Node.js's JSON
schedule and the baseline OpenAPI schema were inspected as machine-readable
formats here. The other entries were inspected as HTML documentation/tables;
this does not establish that their owners offer no separate data feed or API.
Automated extraction stability, request limits, and change-notification mechanisms
would need investigation before selecting a retrieval integration.

### Concrete Contrasts for Reviewing Mappings

The following values are examples observed in the cited publications, not
implemented library outputs:

- Node.js's `v22` entry has an LTS milestone and an end date of `2027-04-30`;
  its historical `v21` entry has no `lts` key. Missing a key cannot be turned
  into an invented LTS date. [S2]
- Python's table gives `2028-10` for Python 3.12 EOL. A conversion must not
  manufacture October 1 or October 31 as an announced exact date. [S4]
- Ubuntu 24.04 LTS has separate standard, Pro, and Legacy endpoints expressed
  as months. Selecting the latest of them would silently assume applicable
  extension coverage. [S7]
- Windows 11 servicing depends on edition, with 24- and 36-month windows in
  the inspected FAQ. Matching only the marketing product name is insufficient. [S9]
- RHEL 10's Python 3.14 stream lists retirement in May 2029, whereas the
  upstream Python 3.14 table lists October 2030. These concern different
  maintenance scopes, so they should not be treated as contradictory dates
  for an interchangeable artifact. [S4, S12]

This last example also distinguishes upstream software from a vendor-maintained
distribution of it. Conversely, two sites may repeat the same original
announcement: two records do not necessarily supply independent evidence.

## What Compatibility Must Preserve

Application compatibility needs both a stable shape and stable meanings.
Successful normalization can preserve a source claim without proving that
the caller's installation satisfies that claim's conditions.

| Dimension | Candidate obligation | Failure if omitted |
| --- | --- | --- |
| Identity and scope | Retain source-local identifiers and verified mappings, release line, edition, distribution/component, and applicable platform where supplied. | Different products or support scopes appear interchangeable. |
| Support capability | Distinguish security fixes, general bug fixes, binary delivery, and assistance; retain source terminology. | An ended capability is hidden by another capability that continues. |
| Entitlement and conditions | Preserve required offering and coverage constraints; allow unresolved applicability. | Available extended coverage is reported as coverage the caller actually has. |
| Time | Retain day/month precision, source time-zone context where provided, endpoint interpretation, and announced versus scheduled status. | Conversion invents precision or moves a boundary to another date. |
| Knowledge state | Distinguish known value, unknown, not reported, and explicitly not applicable where evidence permits. | Missing information becomes false or an invented date. |
| Evidence and revisions | Associate claims with source URL/locator, retrieval time, source revision/publication time when available, and conversion-rule version. | Changed or competing claims cannot be explained or reproduced. |
| Partial coverage | Expose an unsupported mapping or condition explicitly. | A successful-looking product silently loses the information needed for a decision. |

No arbitrary source string should become a new atom during conversion. A finite
library vocabulary can coexist with original labels held as strings. Preserve
unmapped concepts for review rather than guessing that similarly named phases
are equivalent. This is a candidate implementation constraint, not implemented
behavior.

### Illustrative Common Map for Validation

This synthetic map illustrates one Python-derived claim, not the final
`product()` type, an observed return value, or a general schema covering all
the sources above:

```elixir
%{
  schema_version: 1,
  source_product_id: "python",
  release: "3.12",
  lifecycle_claims: [
    %{
      kind: :end_of_support,
      scope: %{distribution: :upstream},
      endpoint: %{value: "2028-10", precision: :month},
      date_status: :scheduled,
      source: %{url: "https://devguide.python.org/versions/"}
    }
  ]
}
```

The useful review question is whether an application can express what it needs
without reading provider-specific fields. A source may supply a claim while
leaving its exact date or applicability unresolved. A proposed query about
support on a particular day must therefore permit an indeterminate answer.
The sample's field names and tags remain proposals; the endpoint does not
define an inclusive/exclusive day boundary. Its precision cannot justify one.

## Critical Comparison of Common-Model Strategies

Compare semantic fidelity, caller effort, conversion failure visibility, and
ongoing maintenance against the same source sample.

| Strategy | Benefits | Drawbacks and maintenance burden |
| --- | --- | --- |
| A small common record with one EOL date | Easy for callers and relatively small initial mapping surface. | Cannot faithfully cover multiple entitlements, partial dates, or component scopes. Cheap only if the public compatibility promise explicitly excludes such cases. |
| A common record mirroring endoflife.date fields | Familiar for the first provider; supports more than one milestone. | Other sources must fit that provider's distinctions. Ambiguous coercions and policy exceptions become continuing maintenance work. |
| A common core with scoped lifecycle claims and provenance | Allows the same application vocabulary while preserving multiple kinds of support and incomplete knowledge. | Requires reviewed concepts, explicit applicability rules, and more demanding usage examples. A generic claim list alone does not make those meanings portable. |
| A common core plus provider-specific extension data | Can retain details outside the initial common vocabulary without immediate schema expansion. | Callers using extensions remain provider-dependent. Extensions must not conceal that a required common query is unsupported. |
| A map of untouched provider payloads | Minimizes semantic conversion in the library and preserves original fields. | Transfers provider parsing and policy interpretation to applications; does not meet the intended common-model goal by itself. |

A common core with explicit claims is a promising option for further validation.
Combining it with documented extensions may bound the initial scope. This is a
research recommendation, not an adopted schema or a commitment to support every
source or policy.

### Map Versus Struct

Both containers can express the same reviewed model. A struct offers a named
Elixir model with declared fields; a documented map can evolve optional keys
with less module coupling. Neither container validates cross-field policy
conditions automatically. Both require public evolution rules, construction
validation, and a policy for unknown values and added concepts. Merely changing
the container does not remove the adapter or semantic-maintenance work.

## How Much Work Does Compatibility Add?

The following ratings are relative engineering judgments for preserving the
observed distinctions, not measured effort, procurement estimates, or promises
of full support.

| Integration scope | Extraction work | Semantic mapping and continuing review |
| --- | --- | --- |
| Node.js release-line schedule | Lower: a small JSON schedule is directly available. | Moderate: optional milestones, phase changes, and planned dates still require rules. |
| Python or PostgreSQL branch/version tables | Moderate: inspect and maintain table extraction or investigate a better feed. | Moderate: precision and phase capabilities, or release-line/version grouping. |
| Ubuntu coverage | Moderate: multiple related tables and policy text. | Higher: offerings, package scope, precision, and applicability. |
| Microsoft product/version lifecycle | Moderate to higher: several policy and product pages contribute context. | Higher: edition/channel identity, servicing versus assistance, and temporal interpretation. |
| RHEL and Application Streams | Moderate to higher: several related catalogues and policies. | Higher: nested scopes, conditional offerings, rolling/dependent streams, and policy transitions. |

These ratings do not compare the quality of the providers. They compare how
much of their information the proposed library would undertake to normalize.
Restricting scope reduces work but also reduces the compatibility offered.

A planning model is:

```text
Initial work = common semantics and schema
             + extraction and mapping rules for each supported source family
             + identity mappings and validation examples
             + regression corpus and documentation

Ongoing work = acquisition-format changes
             + policy and identity changes
             + source-data revisions and reconciliation
             + common-schema evolution and regression review
```

This is an effort decomposition, not a complexity theorem. A new release may
need only new data under an existing rule; a new support offering may require
changes across the common model, adapters, examples, and callers. Source count
alone therefore cannot predict maintenance cost. Runtime and storage also
increase if multiple claims and original evidence are retained; no benchmark
has been run for a proposed representation.

To obtain a numerical estimate, first bound the supported families and questions.
Then implement a separately authorized vertical slice for two contrasting
families, recording time spent on extraction, mapping, developer review, and
regression examples. Record actual policy/format changes over a stated period
before extrapolating recurring effort. No credible person-day figure is
available from this document inspection alone.

## Usage Cases to Validate Before Selecting a Schema

| Review case | Expected common-model behavior for discussion |
| --- | --- |
| An application compares two supported source records about the same release. | Require an explicit identity and scope match; do not infer equivalence from labels alone. |
| A month-only endpoint is queried for a day inside that month. | Retain uncertainty unless a source rule supplies the boundary. |
| Standard coverage ends but extension coverage remains available. | Preserve both claims and the entitlement condition; do not automatically select the latest date. |
| Upstream and distribution-maintained Python have different endpoints. | Keep their scopes separate; do not overwrite one date or declare a conflict without matching scopes. |
| An optional phase is absent or explicitly not applicable. | Preserve the distinction supported by the source rather than filling all cases with one default. |
| Two genuinely equivalent claims disagree. | Retain evidence for both and make the conflict visible; conflict resolution remains an open design choice. |
| A new field, support label, or unsupported concept appears. | Distinguish safe preservation of additional data from inability to fulfill a promised common operation. |

The developer should review which of these questions the first version must
answer. A broad compatibility promise would require most of the semantic work
above. A bounded promise covering named products, capabilities, and source
families is easier to validate and maintain. No scope is selected here.

This note adds research only. The existing API placeholders, prototype,
MissingSig report, earlier records, and unresolved error contract are preserved.
No implemented adapter, completed usage validation, or checked proof is claimed.

## Sources and Reproducibility Limits

Inspected on 2026-12-27. Public pages can change; the examples describe this
inspection rather than guaranteeing future dates. File identifiers below are
Git **blob** IDs, not commit revisions; they must not be used as a commit `ref`.

- [S1: endoflife.date OpenAPI source](https://github.com/endoflife-date/endoflife.date/blob/master/api_v1/openapi.yml), default-branch file fetched through GitHub; blob `083b35831ec256774a83120e0011df54e29ce759`, API version 1.2.1. A preliminary attempt to use that blob ID as a commit ref returned 404; the successful default-branch read supplied the schema. The deployed schema URL was not accessible through the web retrieval tool; no live-response conformance is claimed.
- [S2: Node.js JSON release schedule](https://github.com/nodejs/Release/blob/main/schedule.json), default-branch file fetched through GitHub; blob `63ec0e3eb9894168dac7b7dc55163f99cc3a520f`.
- [S3: Node.js Release Working Group policy](https://github.com/nodejs/Release), release schedule and phase descriptions.
- [S4: Python version status](https://devguide.python.org/versions/), branch table, precision, scheduled dates, and status definitions.
- [S5: PostgreSQL versioning policy](https://www.postgresql.org/support/versioning/), release-line definitions and support table.
- [S6: Ubuntu release cycle](https://ubuntu.com/about/release-cycle), coverage, repositories, and offerings.
- [S7: Ubuntu ESM schedule](https://ubuntu.com/security/esm), coverage endpoints and scope.
- [S8: Microsoft lifecycle definitions](https://learn.microsoft.com/en-us/lifecycle/definitions), servicing, support, and lifecycle terminology.
- [S9: Windows lifecycle FAQ](https://learn.microsoft.com/en-us/lifecycle/faq/windows), edition-dependent servicing windows.
- [S10: Windows 11 Home and Pro lifecycle](https://learn.microsoft.com/en-us/lifecycle/products/windows-11-home-and-pro), product versus release status and stated time-zone context.
- [S11: RHEL lifecycle](https://access.redhat.com/support/policy/updates/errata), lifecycle scope, current extended offerings, and legacy transitions.
- [S12: RHEL Application Streams lifecycle](https://access.redhat.com/support/policy/updates/rhel-app-streams-life-cycle), component lifetimes, rolling/dependent streams, and retirement tables.
