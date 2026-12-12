---
status: accepted
---

# URCL reserves Flag names and exit statuses, but no Action

A Caller that knows URCL but not the CLI should be able to ask for output it can parse,
where the Action offers such a format, and to tell from the exit status whether a command
line was carried out. So URCL reserves a Flag name, `format`, and gives every exit status a
meaning, leaving those of 64 to 125 to the CLI. It still reserves no Action: an Action says
what is done to a Resource, and URCL gives no Action a meaning so that no program reads one
as leaving Resources unchanged. `format` and the exit statuses say nothing about what is
done; they are about how the CLI answers the Caller.

A Reserved Flag serves the Caller, not a Decision. A reserved meaning is never a reason to
permit a command line that would be refused without it. That rules out Flags such as
`--dry-run`: a Policy that permitted `--dry-run` because it changes nothing would rely on
every CLI meaning it, and a CLI that did not would change Resources under it.

`format` takes a value, `--format=json`, so that one Flag covers every format, and a CLI may
offer values of its own. A CLI need not offer `format`, or any one value of it, but where it
offers the Flag it gives it no other meaning. Whether or not it offers `format`, a CLI
selects the format of standard output by no other Flag, so that a Caller never meets a
second way of choosing it.

A refused `format` is never ignored: the CLI exits with 2, or with 3 where the Path names no
Resource, a refusal either way, so no Resource is changed. A CLI may write standard output
on that refusal, such as what went wrong and the next step, so that it can tell the Caller
how to recover, and need not. Where it writes there and the format asked for is defined (a
single `format` whose value is reserved, or one the CLI gives a format for on some Action),
the output should be in that format, so that a Caller may be able to parse it, though it
cannot rely on it. Where the format is not defined, and on the refusal of a command line that
does not conform, which has no Parse in which to find `format`, URCL does not define or
constrain standard output (urcl-ezr).

The exit statuses are split by whether a Resource was changed, not by whose fault the
outcome was. 2 to 6 are refusals: the CLI is sure no Resource was changed. 1 and 64 to 125
are failures and promise nothing about it. What a Caller has to decide next, such as whether
it is safe to try again, depends on whether something changed. Fault, in the manner of
HTTP's 4xx and 5xx, does not tell it that.

3 may stand in for 4 or 5. A CLI that answers 3 for a Path that names no Resource and 5 for
one it may not act on lets a Caller find which Ids exist by trying them. The Specification
makes this a MAY, as HTTP allows 404 for 403, because whether existence is secret depends on
the CLI.

New Reserved Flags, reserved values and exit statuses come only with a new version of the
Specification, and no namespace is set aside for them. The Specification has no version of
its own yet (urcl-ypp).

A CLI gateway is a CLI ([ADR 0003](0003-authorization-is-a-layer-built-on-urcl.md)). One
that passes on a status from 2 to 6 vouches that no Resource was changed, so it relies on
the CLI behind it to conform; in front of a CLI it does not trust to, it maps the statuses
itself or exits with 1.

## Considered options

- **`--json`.** The name many CLIs already use. Rejected because each further format would
  need a Flag of its own, and a CLI could not offer a format URCL does not name.
- **`--accept`, after HTTP's `Accept` header.** Rejected because it names media types and a
  preference order, which a command line does not need, and `format` reads plainly.
- **Make offering `--format=json` a MUST.** Rejected for now: an Action that only streams
  has no single JSON document to give. Whether offering `format` becomes a MUST is left for
  later, with streams of values (urcl-dxf).
- **The `sysexits.h` numbers, such as 64 for a usage error.** Rejected because argparse,
  click, clap and Go's flag package already exit 2 on a bad Flag, and the small numbers are
  the ones such CLIs already use. 64 to 125 stay with the CLI, so a CLI that uses
  `sysexits.h` keeps those numbers as failures of its own.
- **Statuses from 126 up.** Rejected because shells give 126 and 127 their own meanings
  (not executable, not found) and report a signal as 128 plus its number, so a Caller cannot
  tell such a status from one the CLI chose.
- **Widen 6 to "refused for now, may be carried out later".** Rejected: rate limiting is the
  case at hand, and a wider meaning can come with a later version.
- **A catch-all status for any other refusal.** Not added; one can be added when a use
  arises.

## Consequences

- The exit statuses are an implementation duty, not a description of what CLIs already do.
  Python's argparse and click, Rust's clap and Go's flag package exit 2 on a bad Flag, but
  Go's cobra and Node's commander exit 1 unless the author changes them, so an author has to
  tell refused from failed throughout the CLI.
- A CLI's own value of `format` may collide with a value a later version reserves; the
  version bump is where that is handled.
- A Caller that gets 1, a status from 64 to 125, or no status at all knows nothing about
  whether a Resource was changed.
- How a Schema describes output and what standard output holds on a non-zero status are
  settled by [ADR 0005](0005-a-schema-describes-output-per-format-and-per-exit-status.md),
  which also gives a partly completed Action no status of its own. Streams of values are
  left for later (urcl-dxf).

## Amendments

- 2026-12-10: the decision first required nothing on standard output where `format` is
  refused, and where a CLI refuses a command line that does not conform (a rule narrowed to
  refusals so as not to forbid `--help` and the other forms a CLI MAY accept under the
  Specification, section 4, item 5). Both requirements are dropped: a CLI should be able to
  tell the Caller what went wrong and the next step, and the Specification does not
  constrain standard output on exit status 2. The refusal with exit status 2 stays
  (urcl-ezr). The amendment of 2026-12-11 narrows this for a refused `format`.
- 2026-12-10, revised 2026-12-11: `toon` is reserved beside `json` and `yaml`, as a TOON
  document of version 4.4 of the TOON specification carrying the same value `json` would. It
  is a compact Format for a Caller that is a language model, which pays per token. The
  Specification has no released version, so the reservation comes as a change to its draft.
  One rule still covers the three reserved values: standard output is empty or exactly one
  document. Under `json` and `yaml` empty standard output is no document, but TOON writes the
  empty object at the root as an empty document, so under `toon` empty standard output is
  ambiguous. Where the CLI's Schema gives a Shape for that Action, Format and exit status, it
  is the empty object; elsewhere a CLI that offers `toon` SHOULD say which it is. A Schema
  can say only that it is the empty object, by a Shape, so that it is no document is said in
  the CLI's documentation. So a CLI can give the empty object as a result under `toon`, and
  URCL still gives it no TOON spelling of its own. The revision of 2026-12-11 replaced a
  first rule that empty standard output under `toon` is never the empty object (urcl-ezr).
- 2026-12-11: standard output on a refused `format` is no longer wholly unconstrained. A CLI
  still need not write there, but what it writes SHOULD be in the format asked for where
  that format is defined, so that a Caller may be able to parse it; where it is not defined,
  as for `--format=xml` on a CLI with no `xml`, `--format` with no value, `--format=` with an
  empty value or `format` given more than once, standard output stays unconstrained
  (urcl-ezr).
