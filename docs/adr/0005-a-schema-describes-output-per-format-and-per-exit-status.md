---
status: accepted
---

# A Schema describes output per Format and per exit status

A Caller that reads a Schema should be able to tell what an Action prints, so that it can
parse the result and generate code for it. So an Action node gains two optional fields:
`statuses`, which says what some of the Action's exit statuses mean, and `output`, which
lists the Formats the Action offers and, inside each, a Shape by exit status. A Shape is a
JSON Schema, draft 2020-12, embedded whole.

Shapes are given per Format, as OpenAPI keys response content by media type. The two maps
sit side by side on the Action rather than nesting the Format inside the status as OpenAPI
does, because that makes plain the two things a reader asks first, which statuses the Action
exits with and which Formats it offers, and gives the Formats one list. Meanings of statuses
are stated per Action, as OpenAPI states a description per response, not in one map at the
root.

`format` chooses only how output is serialised, not what it holds: where a CLI offers
`format`, it SHOULD write the same fields and values whichever Format is given, as far as
that Format can hold them, and a CLI that wants output with a different set of fields SHOULD
offer another Flag for it, not a value of `format` (`RESERVED-FLAGS.md`, section 3.1). A
Caller picks a Format for the parser it has, not for the data it wants, so the data should
not depend on that choice; a different set of fields is a different request, which another
Flag states. So the Shapes an Action gives are expected to describe the same data for every
Format, though no conformance rule checks it (urcl-ezr).

A Shape is JSON Schema whole because Callers, code generators and models already read it;
MCP's `outputSchema` is one. Its `$ref` is JSON Schema's own, starting from the document
that holds the Shape, so `#/definitions/...` reaches Shapes shared between Actions and
recursive ones. JSON Schema leaves the base of a schema embedded in a document of another
kind to that kind (2020-12 core, 9.1.1), and does not define a reference into a place it
does not know to hold a schema, so URCL defines both: the base is the holding document, and
the value a fragment finds there is read as a JSON Schema. OpenAPI 3.1 relies on the same
reading for `#/components/schemas/...`, by deferring to RFC 3986, section 5.1 for the base
when no `$id` is given.

`format` is implied: the field names of `output` are the Formats an Action offers, and a
Schema that lists `format` among an Action's Flags does not conform. Listing `format` as an
ordinary enum Flag, as first decided for the Reserved Flag, would state the Formats twice
with nothing to keep them equal. OpenAPI likewise ignores a header parameter named `Accept`.

URCL defines no document for a non-zero status beyond one SHOULD: on exit status 6, output
that can hold named fields gives `retry-after`, a duration in the form RFC 3339, Appendix A
gives, which JSON Schema's `duration` format also cites. That appendix calls itself
informational, so URCL names it as the source of the form and not as a normative rule.
Beside it, what a refused `format` writes SHOULD be in the format asked for where that
format is defined
([ADR 0004](0004-urcl-reserves-flag-names-and-exit-statuses-but-no-action.md), amendment of
2026-12-11), which says in which format, not what document.
Neither OpenAPI nor HTTP requires an error body to be an object, and RFC 9457's problem
details are opt-in.

An Action carried out only in part gets no exit status of its own; it exits with 1 or with
one of 64 to 125. HTTP's 207 is useful only with the multistatus body WebDAV defines
(RFC 4918), and what a part is differs by Action.

## Considered options

- **One Shape per Action, as Smithy has.** Smithy gives an operation one output shape and
  lists its errors apart, and puts the format in a protocol trait on the service. Rejected:
  a URCL Action can offer several Formats whose output differs in form, and a Caller
  chooses the Format per command line. The cost of Shapes per Format is that `yaml` and
  `toon` carry the same value as `json`, and by the SHOULD above every Format of an Action
  carries the same data, so the entries say the same thing once per Format. No conformance
  rule checks that they agree, because whether two Shapes are equivalent cannot be checked in
  general, and neither HTTP nor OpenAPI gives such a guarantee.
- **The Format nested inside the status, as OpenAPI does.** Rejected for the reason above.
  The cost of two maps is that a status is spoken of in two places, `statuses` and
  `shapes`, with nothing tying them.
- **A value of `format` that selects fields, such as `--format=summary`.** Rejected: the
  Format a Caller can parse would then decide which data it gets, and the Shapes of two
  Formats of one Action would describe different data. Another Flag selects the fields.
- **A map of statuses at the root.** Rejected: what a status means depends on the Action.
- **Shape nodes of URCL's own, built on the types of `SCHEMA.md`, section 3.6; a named
  subset of JSON Schema; Smithy's shape language.** Rejected for JSON Schema whole, which
  Callers, code generators and models already read. Its cost is the first consequence
  below.
- **`format` as an ordinary enum Flag in the Schema.** Rejected because the Formats would be
  stated twice, in `flags` and in `output`.
- **A URCL-defined error document, such as RFC 9457 problem details.** Not added; the
  `retry-after` SHOULD covers the case at hand.
- **An exit status for a partly carried out Action, after HTTP's 207.** Rejected for the
  reason above.
- **A reference node for a status entry.** Rejected: a status entry holds one string, so a
  reference would replace a string with a string.

## Consequences

- Conformance of a Schema now leans on an outside specification, JSON Schema 2020-12, and one
  document holds two `$ref` rules, that of `SCHEMA.md`, section 4 in the tree and JSON
  Schema's inside a Shape, as an OpenAPI 3.1 document does.
- A tool that copies referenced values into one document has to rewrite the `$ref`s of the
  Shapes it moves, since each keeps the base of the file it was written in.
- A Caller without the Schema learns nothing from a status of 64 to 125.
- Streams of values (urcl-dxf), Formats such as `csv` and `tsv` (urcl-7pr), the Format in
  force without `format` (urcl-fgr), and decoupling the Schema format from the Specification
  (urcl-ad1) are left for later.

## Amendments

- 2026-12-10: the decision first said nothing tied the Shapes of two Formats. A CLI that
  offers `format` now SHOULD write the same data whichever Format is given, and SHOULD offer
  another Flag, not a value of `format`, for a different set of fields, so the Shapes of an
  Action's Formats are expected to describe the same data (urcl-ezr).
- 2026-12-10: `toon` became a reserved value of `format`
  ([ADR 0004](0004-urcl-reserves-flag-names-and-exit-statuses-but-no-action.md)). A Shape
  under `toon` is matched against the value the TOON document carries, as one under `yaml`
  is, and the Shapes under `json`, `yaml` and `toon` are expected to give the same reference.
  Under `toon` a Shape means standard output holds exactly one document, as under any
  Format, and TOON writes the empty object at the root as an empty document, so there empty
  standard output is the empty object and the Shape decides whether it is allowed
  (urcl-ezr).
