# EOL Information and Candidate Use Cases

Research date: 2026-12-26

Status: Initial research for developer review.

This note supports the [decision to refine specifications through usage scenarios](../decision/0002-refine-specifications-through-usage-scenarios.md).
It summarizes primary sources and proposes candidate scenarios. These candidates
are project interpretations of the sources, not validated user requirements.

## What EOL Information Describes

End-of-life (EOL) information describes the lifecycle of a product or release:
which maintenance or support is available, when it changes or ends, and under
what conditions. For example, Node.js describes EOL as the point after which a
release line receives no further project updates, including security patches.
Cisco uses EOL for a process containing several business and technical
milestones. The term therefore needs the publisher's context. [S1] [S2]

A useful working interpretation for this library is **product and release
lifecycle information**, rather than a single universal expiry date. This is
a research conclusion to review when refining the specification.

## Milestones and Conditions Found in Official Sources

| Concept | What it tells a user | Example source |
| --- | --- | --- |
| Release identity and date | Which product branch or release the information concerns, and when it became available. | Python publishes branch, first-release, status, and EOL columns. [S3] |
| End of active maintenance | Whether ordinary bug fixes have stopped while security maintenance may continue. | Python distinguishes bugfix and security phases. [S3] |
| End of servicing or support | Which updates or assistance stop under a particular policy. | Microsoft distinguishes servicing, support, Mainstream Support, and Extended Support. [S4] |
| Extended or commercial coverage | Whether additional maintenance is available, with eligibility and coverage conditions. | Ubuntu distinguishes standard maintenance, Ubuntu Pro coverage, and a Legacy add-on. [S5] |
| End of sale and last support date | Whether purchasing has ended and whether existing installations can still receive support. | Cisco defines these as separate milestones. [S2] |
| Retirement and deprecation | Whether a service is being withdrawn or a feature is no longer actively developed. | Microsoft distinguishes deprecation, removal, and service retirement. [S4] |
| Support window tied to later releases | Which branches are covered by a moving maintenance policy. | Elixir distinguishes bug-fix and security coverage by minor branch. [S6] |

These concepts are not interchangeable. Microsoft support phases have different
benefits; Ubuntu coverage also depends on packages and subscriptions. A latest
release, an LTS label, or an available commercial offering alone does not
establish that a particular installation receives all required support.
[S4] [S5] [S7]

Elixir also documents Elixir/Erlang compatibility separately from maintenance
coverage. Compatibility and support status answer different questions. [S6]

## Where the Information Comes From

Maintainers and vendors publish lifecycle policies, schedules, and notices,
as illustrated above. The external service [endoflife.date](https://endoflife.date/)
collates lifecycle information across products and exposes an API and calendar
feeds. Its contribution guide describes the underlying product data. [S8] [S9]

Consequently, lifecycle information is not exclusive to that service. For
research and later examples, distinguish the original publisher, an aggregator,
and the copy supplied by a caller. Our proposed practice is to retain source
references and observation dates so that interpretations can be checked later.

## Representation Differences Relevant to Normalization

The endoflife.date API v1 schema separates lifecycle flags from dates and
includes product-specific optional phases. Examples from its documented
semantics are: [S10]

| Field or combination | Meaning that must remain distinguishable |
| --- | --- |
| `isEol` and `eolFrom` | A reported EOL state and its date are separate facts; the date can be unknown. |
| Omitted `eoasFrom` versus `eoasFrom: null` | The active-support phase is absent for the product versus its end date being unknown. |
| `isEoes` and `eoesFrom` | Extended-support eligibility and unknown dates require the surrounding fields; a null date alone is ambiguous. |
| `isMaintained` | Some support may remain, including extended support; this is broader than ordinary maintenance. |

The contribution guide also permits dates or booleans for some source-data
milestones, so the underlying repository representation and API representation
should not be assumed identical. [S9]

Python's schedule contains month-level dates and identifies scheduled dates
that can change. Its security phase can also provide source-only releases.
Calendar precision, provisional schedules, and the form of delivered fixes can
therefore matter to users. [S3]

Research implication: normalization needs an explicit account of source meaning.
Unknown dates, inapplicable phases, and lack of evidence should not silently
become an unconditional statement that a product is supported or unsupported.
The concrete representation remains to be designed.

## Candidate Usage Scenarios

The following scenarios are inferred from the policies and data distinctions
above, except for the CI-coverage use explicitly supplied by the developer on
2026-12-27. No application outcome study has been performed.
The references identify the motivation, rather than evidence that these actors
already use this library.

| Candidate user | Information needed | What they want to check or decide | Basis |
| --- | --- | --- | --- |
| Developer maintaining a CI matrix | Currently supported release lines/versions, the applicable maintenance criterion, evaluation time, and separate compatibility constraints. | Obtain information needed to cover the supported version set in CI. Release granularity and combination coverage still need review. | Developer-stated intended use, 2026-12-27; [application-value analysis](application-value-of-lifecycle-semantic-distinctions.md#developer-stated-use-cover-currently-supported-versions-in-ci). |
| Developer integrating lifecycle data | Supplied records, product and release identity, milestone meanings, and missing-value semantics. | Convert existing data into a consistent representation for an application without fetching it again. | [S9] [S10] |
| Application maintainer | Runtime branch, available maintenance, and support schedule. | Choose a maintained deployment target and decide when to investigate an upgrade. | [S1] [S3] [S6] [S7] |
| Operations or security engineer | Installed-version inventory, security-maintenance status, applicable coverage, and reference date. | Identify installations needing attention and prioritize an upgrade or coverage review. | [S1] [S4] [S5] |
| Migration planner | Upcoming lifecycle milestones, schedule precision, and maintenance phases. | Plan and budget a migration before relevant coverage ends. | [S2] [S3] [S5] |
| Support or procurement manager | Standard and optional coverage, eligibility, and contract conditions. | Compare migration with obtaining additional support for the required period. | [S2] [S4] [S5] |
| Hardware fleet manager | Product identity, sales discontinuation, and last support date. | Separate purchase availability from the need to replace deployed equipment. | [S2] |
| Reviewer of a lifecycle report | Source references, observation dates, policy context, and unresolved information. | Explain why a report reached a conclusion and whether it needs rechecking. | Project inference from [S3] [S9] [S10]. |

Lifecycle status can inform security triage, but it does not establish that a
specific installation is vulnerability-free. Likewise, a lifecycle record
alone cannot establish a customer's entitlement or an application's
compatibility. These are limits of the proposed interpretation. [S1] [S5] [S6]

## Questions for Subsequent Specification Work

Following the [normalization-first decision](../decision/0002-refine-specifications-through-usage-scenarios.md),
use this research to select and review initial scenarios. Questions still open
include:

- Which source representations and product categories should the first scenarios cover?
- How should product identity, release identity, support provider, and coverage conditions be represented?
- How should known dates, partial dates, unknown values, and inapplicable phases be distinguished?
- Should normalization preserve reported status, derive status for a supplied date, or expose these as separate operations?
- If date-based judgments are offered, what do the boundary day and any time-zone assumptions mean?
- What provenance should accompany supplied data, and how should conflicting or stale information be exposed?

These questions are not API commitments. Developer review of scenarios and
expected results is validation. Later tests and proofs can check implementation
against the resulting specification; they cannot by themselves establish that
external lifecycle announcements are accurate or current.

## Sources

All sources were consulted on 2026-12-26. Policies and schemas can change;
this note records their conceptual distinctions without copying a current
product-status inventory.

- [S1]: Node.js, End-Of-Life.
- [S2]: Cisco, End-of-Life Policy.
- [S3]: Python Developer's Guide, Status of Python versions.
- [S4]: Microsoft Lifecycle, Lifecycle Terms and Definitions.
- [S5]: Canonical, Ubuntu release cycle.
- [S6]: Elixir, Compatibility and deprecations.
- [S7]: Node.js, Node.js Releases.
- [S8]: endoflife.date, project homepage.
- [S9]: endoflife.date, Contributing guide.
- [S10]: endoflife.date, API v1 OpenAPI schema.

[S1]: https://nodejs.org/en/about/eol
[S2]: https://www.cisco.com/c/en/us/products/eos-eol-policy.html
[S3]: https://devguide.python.org/versions/
[S4]: https://learn.microsoft.com/en-us/lifecycle/definitions
[S5]: https://ubuntu.com/about/release-cycle
[S6]: https://elixir.hexdocs.pm/compatibility-and-deprecations.html
[S7]: https://nodejs.org/en/about/previous-releases
[S8]: https://endoflife.date/
[S9]: https://endoflife.date/contribute
[S10]: https://github.com/endoflife-date/endoflife.date/blob/master/api_v1/openapi.yml
