# URCL Reserved Flags

Status: draft. No CLI has been built against this list yet.

## 1. Introduction

A Reserved Flag is a Flag whose name URCL gives one meaning for every CLI, so that a Caller
that knows URCL but not the CLI can use it. This document lists the Reserved Flags and the
rules for each. The Specification ([`SPEC.md`](SPEC.md), section 4) makes every requirement
here binding on a conforming CLI, and forbids a CLI to give a Reserved Flag any other
meaning.

The requirement words are those of the Specification, section 2, and as there, each
requirement binds a CLI. Capitalised terms are defined in [`GLOSSARY.md`](GLOSSARY.md).

## 2. What a Reserved Flag is for

A Reserved Flag serves the Caller, not a Decision. A reserved meaning is never a reason to
permit a command line that would be refused without it, so URCL reserves no Flag such as
`--dry-run`, whose meaning would be a reason to permit one.

A CLI need not offer a Reserved Flag. Where it offers one, the Flag has the meaning given
here. Some rules bind a CLI whether or not it offers the Flag: for `format`, that no other
Flag selects the format (section 3.1), that `format` is refused with exit status 2 and that
what such a refusal writes to standard output should be in the format asked for where that
format is defined (section 3.2), and that output on exit status 6 in a format with named
fields should hold `retry-after` where the CLI knows how long to wait (section 3.3).

A new Reserved Flag, or a new reserved value of one, comes only with a new version of the
Specification, and no part of the Flag names or values is set aside for later reservations
(urcl-ypp).

## 3. The Reserved Flags

There is one Reserved Flag, `format`. It is given with a value.

### 3.1 What `format` means

`format` chooses the format of what the CLI writes to standard output. It never changes
what the command line reads or changes; how far it may change the output is set out below.

These values are reserved:

- `json`: a JSON text (RFC 8259) encoded in UTF-8.
- `yaml`: a YAML 1.2 document, read with the YAML 1.2 Core schema and encoded in UTF-8. It
  holds only values JSON can represent: mappings with string keys, sequences, strings,
  numbers, `true`, `false` and `null`. It carries the same value that `json` would.
- `toon`: a TOON document (Token-Oriented Object Notation) as version 4.4 of the TOON
  specification defines it (https://github.com/toon-format/spec, `SPEC.md`, a Working Draft
  dated 2026-10-08), encoded in UTF-8. TOON encodes the JSON data model, and the document
  carries the same value that `json` would. A TOON encoder normalises how a number is
  written, so `1.0` appears as `1` and `-0` as `0`: the value is the same, not its spelling.
  The TOON version is part of the reserved value, so a later version of TOON comes in only
  with a later version of the Specification (section 2). `toon` is reserved as a compact
  Format for a Caller that is a language model and pays per token (urcl-ezr).

A CLI MAY offer values of its own, with no prefix and no registry. For such a value, the CLI
says what the format is.

A CLI chooses, for each Action, which values of `format` it offers, possibly none. `json` is
not required.

`format` is the only way to choose a format. A CLI MUST NOT select the format of standard
output by any other Flag, such as `--json` or `--output=json`.

Where a CLI offers `format`, it SHOULD keep to what `format` is for (urcl-ezr):

- `format` SHOULD choose only how the output is serialised; it is not a way to choose what
  the output holds.
- A CLI SHOULD write the same data whichever Format is given: the same fields and the same
  values under `--format=yaml`, `--format=json`, `--format=toon` and a Format of the CLI's
  own, as far as that Format can hold them. Between `json`, `yaml` and `toon` this already
  holds, since `yaml` and `toon` carry the same value that `json` would (above); the SHOULD
  adds the Formats of the CLI's own.
- A CLI that wants to offer output with different fields SHOULD offer another Flag for
  that, not a value of `format`.

### 3.2 When `format` is refused

`format` is never ignored. A CLI MUST refuse each of these with exit status 2:

- a value the Action does not offer, which is every value on an Action that offers none;
- `--format` with no value;
- `--format=`, with an empty value;
- `format` given more than once.

The Path is judged before `format` (Specification, section 4): where the Path names no
Resource, the CLI exits with 3, not 2, whatever `format` is. That is still a refusal.

Where `format` is refused, a CLI MAY write to standard output, for example what went wrong
and what to do next, and need not.

Where the CLI does write there and the format asked for is defined, standard output SHOULD
be in that format, as section 3.3 gives it for a `format` that is not refused: for `json`,
`yaml` and `toon`, exactly one document (urcl-ezr). The format asked for is defined when
`format` has exactly one occurrence and its value is a reserved value, or a value of the
CLI's own that the CLI gives a format for on some Action, such as `--format=json` on an
Action that does not offer `json`. It is not defined for a value the CLI gives no format,
such as `--format=xml` on a CLI with no `xml`, for `--format` with no value, for `--format=`
with an empty value, or for `format` given more than once; there URCL does not define or
constrain standard output.

So where the format asked for is defined, a Caller may be able to parse what a refusal
writes as that format, but cannot rely on it: this is a SHOULD, and the CLI may write
nothing.

### 3.3 Standard output

Where `format` is given and not refused, the CLI MUST write standard output in that format.
Where `format` is refused, section 3.2 says what standard output may hold, and in which
format it should be where the format asked for is defined.

- For `json`, `yaml` and `toon`, standard output MUST be either empty or exactly one
  document in that format, whatever the exit status. On exit status 0, that document is the
  result of the command line. Under `json` and `yaml`, empty standard output means the CLI
  wrote no document; under `toon` it can also be the empty object, as follows.
- For a value of the CLI's own, the CLI says what standard output holds.

TOON version 4.4 encodes an empty object at the root as an empty document, with no lines (its
section 8), and gives an encoder no other way to write it: an encoder writes no blank line,
comment line or trailing newline (its sections 5.1 and 12). TOON also decodes an empty
document to the empty object (its section 5). So under `toon`, empty standard output alone
does not say whether the CLI wrote no document or wrote the empty object. Where the CLI's
Schema gives a Shape for that Action, `toon` and exit status, standard output holds exactly
one document ([`SCHEMA.md`](SCHEMA.md), section 3.8), so empty standard output there is the
TOON document of the empty object, and it matches or fails the Shape as the empty object
does. Where no Shape is given, a Caller cannot tell the two apart from the output, and a CLI
that offers `toon` SHOULD say which it is. Its Schema can say only that it is the empty
object, by a Shape for that exit status, since an exit status with no Shape says nothing
about standard output; that it is no document can be said only in its documentation. URCL
gives the empty object no TOON spelling of its own (urcl-ezr).

On exit status 6, where a CLI writes standard output in a format that can hold named fields
and knows how long the Caller has to wait, the output SHOULD have a top-level field
`retry-after`: a duration in the ISO 8601 form, as the duration rule of RFC 3339, Appendix A
gives it, such as `PT30S`, counted from when the CLI exits. URCL defines no other document
for a non-zero status (urcl-ezr).
A Schema can describe what standard output holds for each Format and exit status
([`SCHEMA.md`](SCHEMA.md), section 3.8).

Without `format`, standard output SHOULD be text meant for a person to read. URCL defines no
form for it.

A command line that does not conform has no Parse, so no `format` can be found in it. Where a
CLI refuses such a command line, there is no format asked for, and URCL does not define or
constrain standard output, as for a refused `format` whose format is not defined (section
3.2). One it accepts under section 4, item 5 of the Specification is outside this
document.
