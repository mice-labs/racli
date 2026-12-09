# URCL: Uniform Resource Command Line

Status: draft. No CLI gateway has been built against this Specification yet.

## 1. Introduction

A program in front of a REST service can decide who may do what, because every HTTP request
has the same shape: a method and a resource identifier. A command line has no such shape.
What `tool a b --c d` means depends on the program, so a check written against the raw
tokens has to guess, and a Caller who wants to get past the check looks for the guess that
is wrong.

URCL is a convention that gives a command line one shape: a Path that names a Resource, an
Action taken on it, and Flags. A program that knows only this Specification can then say
which Path, Action and Flags a conforming command line has, whatever the CLI; and for a
conforming CLI (section 4) the Path names a Resource the command line acts on.

This Specification defines the format of a command line and what a CLI and a CLI gateway
must do for that format to be relied on. It does not define a form for a Policy, how a
Decision is made, how a Policy matches Ids, or how a Principal is verified. The format of a
Schema is defined separately, in [`SCHEMA.md`](SCHEMA.md).

Capitalised terms are defined in [`GLOSSARY.md`](GLOSSARY.md).

## 2. Requirement words

The key words MUST, MUST NOT, SHOULD, SHOULD NOT and MAY are to be interpreted as described
in RFC 2119 and RFC 8174 when, and only when, they appear in capitals.

Each requirement binds a CLI or a CLI gateway. A command line is not bound: it conforms or
it does not.

## 3. The command line

A token is a sequence of octets, as the operating system hands it to the program; this
Specification says nothing about how a shell produces tokens.

### 3.1 Grammar

A command line conforms when it is a Path, then exactly one Action, then zero or more Flags:

```
command-line = path action *flag
path         = *segment
```

Each element is one token. In ABNF (RFC 5234), over the octets of a token:

```
segment       = segment-first *OCTET
action        = name
flag          = "--" name [ "=" value ]

name          = lower *( lower / DIGIT / "-" )
lower         = %x61-7A                ; a-z
segment-first = %x00-2C / %x2E-FF      ; any octet except "-"
value         = *OCTET
```

- A Path can be empty. An empty Path names the CLI itself.
- A Segment is not empty and does not start with `-`. It is otherwise unrestricted, and the
  grammar does not say whether it is a Collection or an Id.
- A Flag's value is everything after the first `=` in its token. It can be empty, and
  `--name=` (an empty value) is distinct from `--name` (no value).
- A Flag name can appear more than once.
- There is no single-dash form, no bundling of Flags, and no bare `--`.

### 3.2 Parsing

This procedure finds the Parse of a command line that matches the grammar, and fails on one
that does not:

1. Take the longest run of leading tokens that do not start with `-`. These are the
   positional tokens.
2. Fail if there is no positional token, or if the last one does not match `name`. The last
   one is the Action.
3. The positional tokens before the Action are the Segments of the Path. Fail if any is
   empty.
4. Fail if any token after the positional tokens does not match `flag`.

A conforming command line has exactly one Parse, and any other command line has none.
Finding it needs nothing but the tokens: no knowledge of the CLI, and no Schema.

### 3.3 The Parse

The Parse of a conforming command line is:

- its **Path**: the Segments, in order;
- its **Action**;
- its **Flags**, grouped by name: for each name, in order of first appearance, the list of
  its occurrences in order, each occurrence being either a value or no value. A name given
  once has a list of one.

A Segment or a value is the octets of its token as given, with no decoding and no
normalisation. Nothing else is part of the Parse: not standard input, not the environment,
not the working directory, not any file.

### 3.4 Examples

Conforming:

| Command line | Path | Action | Flags |
|---|---|---|---|
| `help` | (empty) | `help` | |
| `version` | (empty) | `version` | |
| `inbox help` | `inbox` | `help` | |
| `inbox bob message list --state=unread --json` | `inbox bob message` | `list` | `state`: [`unread`], `json`: [no value] |
| `inbox bob message 3f2a show` | `inbox bob message 3f2a` | `show` | |
| `outbox alice message create --to=bob --to=carol --subject=hi` | `outbox alice message` | `create` | `to`: [`bob`, `carol`], `subject`: [`hi`] |
| `cloud aws sqs MyQueue describe` | `cloud aws sqs MyQueue` | `describe` | |
| `inbox list message show` | `inbox list message` | `show` | |

In the last row `list` is a Segment: only the last positional token is the Action.

Not conforming:

| Command line | Why |
|---|---|
| (no tokens) | no Action |
| `--help` | no Action |
| `inbox bob message List` | `List` does not match `name` |
| `inbox bob message list --state unread` | `unread` does not match `flag` |
| `inbox list -v` | `-v` does not match `flag` |
| `inbox --json list` | `list` comes after a Flag and does not match `flag` |
| `inbox bob message show -- 3f2a` | neither `--` nor `3f2a` matches `flag` |

## 4. The CLI

A CLI conforms when it meets every MUST in this section.

1. **Agreement with the Parse.** A CLI MUST read a conforming command line as its Parse
   gives it (section 3.3): the Path names a Resource, the Action is what is done to it, and
   the Flags are as parsed. Which Segments are Collections and which are Ids, and which
   Member of a Collection an Id picks out, is for the CLI to say.
2. **Containment.** A CLI MUST treat each Resource a Path passes through as bounding the
   next: `inbox bob message 3f2a show` fails when bob's `inbox` has no Member with the Id
   `3f2a`. A CLI MUST NOT read or change a Resource outside the one the Path names unless a
   Flag value gives that Resource's Id, as `--to=bob` gives the Id of the `inbox` that
   `outbox alice message create --to=bob` adds to.
3. **Literal values.** A CLI MUST NOT treat a Flag value as the location of something
   outside its own Resources that it then reads, such as a file path or a URL. A value MAY
   be the Id of one of the CLI's Resources, as in `--to=bob`. A CLI that takes input too
   large for a Flag value SHOULD read it from standard input.
4. **Reach.** Everything a CLI lets a Caller read or change in a Resource MUST be available
   through a conforming command line.
5. **Other forms.** A CLI MAY also accept command lines that do not conform, such as
   `--help`. Section 5 makes those unavailable through a conforming CLI gateway.
6. **Actions.** A CLI chooses its own Actions. This Specification reserves none and gives
   none a meaning: no Action, `list` and `show` included, is defined to leave Resources
   unchanged. `help` and `version`, where a CLI offers them, are Actions like any other
   (`snailbox help`, `snailbox inbox help`, `snailbox version`).
7. **More than one Id for a Member.** A CLI MAY accept more than one Id for the same Member
   of a Collection, such as a unique prefix of its full Id, in a Path or in a Flag value.

This Specification places no requirement on how a CLI uses its environment, working
directory or configuration; section 5 binds the CLI gateway instead.

Guidance for CLI authors:

- Anything that might need to be permitted separately SHOULD be its own Action, not a Flag
  value: `delivery 3f2a archive`, not `delivery 3f2a update --state=archived`.
- Whoever the Caller acts as SHOULD be given by an Id in the Path, not by a Flag:
  `inbox bob message list`, not `inbox list --as=bob`; and
  `outbox alice message create --to=bob`, not `message create --from=alice --to=bob`. A
  Decision made on the Path then covers it without reading any Flag.
- At any one position in a Path a CLI SHOULD accept either Collections or Ids, not both, so
  that `user admin show` cannot mean both the Member `admin` and a Collection `admin`. A
  conforming Schema reads each position one way ([`SCHEMA.md`](SCHEMA.md), section 3.2), so
  for a CLI that accepts both, no conforming Schema describes both readings.
- A Collection SHOULD be named with a singular noun.
- A CLI SHOULD NOT accept more than one Id for a Member (item 7) wherever a Policy is
  expected to name that Member, in a Path or in a Flag value (section 6.3).

## 5. The CLI gateway

A CLI gateway conforms when it meets every MUST in this section.

1. It MUST parse a command line by section 3 and MUST refuse one that does not conform.
2. It MUST NOT use a Schema, or any other knowledge of the CLI, to parse.
3. It MUST attribute each command line to a Principal that the command line did not supply.
4. It MUST make the whole Request available to the Decision: the Principal, which CLI the
   command line is for, and the Parse. How it learns which CLI a command line is for, and
   how the Decision is made, are outside this Specification.
5. When it runs a command line, it MUST pass the tokens to the CLI unchanged.
6. It MUST run the CLI with an environment, working directory and configuration that the
   Caller did not choose.
7. It MAY hold a Schema for a CLI and refuse a conforming command line the Schema does not
   describe. It MUST NOT let a Schema change the Parse, and MUST NOT run, on account of a
   Schema, a command line it would otherwise refuse. It MUST NOT refuse or run a command
   line on account of a Schema that does not conform. The Schema format, and which command
   lines a Schema describes, are defined in [`SCHEMA.md`](SCHEMA.md).

## 6. Security considerations

### 6.1 What URCL assumes

The Caller is untrusted: for example an AI model that has read attacker-controlled text and
will try any command line that gains it access. The CLI and the CLI gateway are trusted, and
sections 6.3 to 6.5 assume that both conform.

### 6.2 A format enforces nothing by itself

URCL makes a command line checkable. It does not make the check unavoidable. If the Caller
can run the CLI directly, or reach what the CLI reaches by another route (its database file,
its server), a CLI gateway decides nothing. A deployment has to make the CLI gateway the
only route, for instance by running the CLI as an operating-system user the Caller is not.
How is outside this Specification.

### 6.3 A CLI gateway sees Ids, not Members

A CLI gateway cannot look inside the CLI's data, so it has each Id only as written. Where a
CLI accepts two Ids for one Member, that Member reaches the CLI gateway as two different
texts, in a Path or in a Flag value. A Decision that names the Member by one Id does not
apply to the other: a Policy that refuses `inbox payments`, or `--to=payments`, does not
refuse a shorter Id the CLI takes for the same Member.

A Decision that names only a Resource above the Member is unaffected, provided each Member
the Path passes through down to that Resource has a single Id: containment (section 4,
item 2) keeps the Member inside that Resource whichever of its Ids is used.

Hence the guidance in section 4 against a second Id wherever a Policy is expected to name a
Member.

### 6.4 Standard input is not part of the Request

A Decision can depend on Flags, so it can limit who a message is sent to when the recipients
are given in Flag values, as far as the CLI accepts a single Id for each (section 6.3).
Standard input is not in the Request, so a Decision cannot limit what a body read from
standard input says.

### 6.5 Literal values keep the CLI from being a confused deputy

Behind a CLI gateway the CLI usually runs with rights the Caller lacks. A Flag value the CLI
opened as a file would let the Caller read whatever the CLI can read; section 4, item 3
forbids it.

### 6.6 What a CLI gateway cannot verify

Section 4 binds the CLI, and nothing in a command line shows whether a CLI keeps to it. In
front of a CLI that breaks containment, or reads Flag values as file paths, a conforming CLI
gateway still parses, refuses and attributes as section 5 requires, but sections 6.3 to 6.5
no longer hold.
