# RACLI: Resource-Action Command Line Interface

Status: draft. No CLI gateway has been built against this Specification yet.

## 1. Introduction

A program in front of a REST service can decide who may do what, because every request has
the same shape: a method and a resource identifier. A command line has no such shape. What
`tool a b --c d` means depends on the program, so a check written against the raw tokens has
to guess, and a Caller who wants to get past the check looks for the guess that is wrong.

RACLI is a convention that gives a command line one shape: a Path that names a Resource, an
Action taken on it, and Flags. A program that knows only this Specification can then say
which Path, Action and Flags a command line has, for any CLI; and for a conforming CLI
(section 4) the Path names the Resource the command line acts on.

This Specification defines the format of a command line and what a CLI and a CLI gateway
must do for that format to be relied on. It does not define a policy notation, how a
decision is made, how a Principal is verified, or the format of a Schema.

Capitalised terms are defined in [`GLOSSARY.md`](GLOSSARY.md).

## 2. Requirement words

The key words MUST, MUST NOT, SHOULD, SHOULD NOT and MAY are to be interpreted as described
in RFC 2119 and RFC 8174 when, and only when, they appear in capitals.

Each requirement names the party it binds: a command line, a CLI, or a CLI gateway.

## 3. The command line

A command line is the sequence of tokens given to a CLI, not counting the token that names
the program. A token is a sequence of octets, as the operating system hands it to the
program; this Specification says nothing about how a shell produces tokens.

### 3.1 Grammar

A conforming command line is a Path, then exactly one Action, then zero or more Flags:

```
command-line = path action *flag
path         = [ collection *( id collection ) [ id ] ]
```

Each element is one token. In ABNF (RFC 5234), over the octets of a token:

```
collection = name
action     = name
id         = id-first *OCTET
flag       = "--" name [ "=" value ]

name       = lower *( lower / DIGIT / "-" )
lower      = %x61-7A                ; a-z
id-first   = %x00-2C / %x2E-FF      ; any octet except "-"
value      = *OCTET
```

This grammar is the definition. Section 3.2 is a procedure that implements it.

- A Path MAY be empty. An empty Path names the CLI itself.
- An Id is not empty and does not start with `-`. It is otherwise unrestricted.
- A Flag's value is everything after the first `=` in its token. It MAY be empty, and
  `--name=` (an empty value) is distinct from `--name` (no value).
- A Flag name MAY appear more than once.
- There is no single-dash form, no bundling of Flags, and no bare `--`.

### 3.2 Parsing

A command line is parsed as follows. A command line that fails any step does not conform.

1. Take the longest run of leading tokens that do not start with `-`. These are the
   positional tokens; every token after them has to be a Flag.
2. There MUST be at least one positional token. The last one is the Action and MUST match
   `name`.
3. The positional tokens before the Action are the Path. Counting from one, each
   odd-numbered token is a Collection and MUST match `name`; each even-numbered token is an
   Id and MUST NOT be empty.
4. Each token after the positional tokens MUST match `flag`.

A conforming command line has exactly one parse, and any other command line has none.
Finding it needs nothing but the tokens: no knowledge of the CLI, and no Schema.

### 3.3 Parse result

The parse of a conforming command line is:

- the **Path**: the Collections and Ids, in order;
- the **Action**;
- the **Flags**: for each name, in order of first appearance, the list of its occurrences in
  order, each occurrence being either a value or no value. A name given once has a list of
  one.

An Id or a value is the octets of its token as given, with no decoding and no normalisation.
Nothing else is part of the parse: not standard input, not the environment, not the working
directory, not any file.

### 3.4 Examples

Conforming:

| Command line (after the program name) | Path | Action | Flags |
|---|---|---|---|
| `help` | (empty) | `help` | |
| `version` | (empty) | `version` | |
| `inbox help` | `inbox` | `help` | |
| `inbox bob message list --state=unread --json` | `inbox bob message` | `list` | `state`: [`unread`], `json`: [no value] |
| `inbox bob message 3f2a show` | `inbox bob message 3f2a` | `show` | |
| `outbox alice message create --to=bob --to=carol --subject=hi` | `outbox alice message` | `create` | `to`: [`bob`, `carol`], `subject`: [`hi`] |
| `inbox list message show` | `inbox list message` | `show` | |

In the last row `list` is an Id: it stands in an even-numbered position.

Not conforming:

| Command line | Why |
|---|---|
| (no tokens) | no Action |
| `--help` | no Action |
| `inbox bob message list --state unread` | `unread` does not match `flag` |
| `inbox list -v` | `-v` does not match `flag` |
| `inbox --json list` | `list` comes after a Flag and does not match `flag` |
| `Inbox list` | `Inbox` does not match `name` |
| `inbox bob message show -- 3f2a` | neither `--` nor `3f2a` matches `flag` |

## 4. The CLI

A CLI conforms when it meets every MUST in this section.

1. **Agreement with the parse.** A CLI MUST read a conforming command line as its parse
   gives it (section 3.3): the Path names the Resource, the Action is what is done to it,
   and the Flags are as parsed. Which member of a Collection an Id picks out is for the CLI
   to say (item 7).
2. **Containment.** A CLI MUST treat each Resource in a Path as bounding the next: it
   reaches a member of a nested Collection only when that member really is inside the parent
   the Path gives. `inbox bob message 3f2a show` fails when `3f2a` is not in bob's `inbox`.
   A command line that reads or changes a Resource other than the one its Path names MUST
   name that Resource in a Flag, as `--to=bob` does in
   `outbox alice message create --to=bob`.
3. **Literal values.** A CLI MUST NOT treat a Flag value as the location of something
   outside its own Resources that it then reads, such as a file path or a URL. A value MAY
   name one of the CLI's Resources, as `--to=bob` does. Input too large or too awkward for a
   Flag is read from standard input.
4. **Reach.** Everything a CLI lets a Caller read or change in a Resource MUST be available
   through a conforming command line.
5. **Other forms.** A CLI MAY also accept command lines that do not conform, such as
   `--help`. Section 5 makes those unavailable through a conforming CLI gateway.
6. **Actions.** A CLI chooses its own Actions. This Specification reserves none and gives
   none a meaning: no Action, `list` and `show` included, is defined to leave Resources
   unchanged. `help` and `version`, where a CLI offers them, are Actions like any other
   (`snailbox help`, `snailbox inbox help`, `snailbox version`).
7. **More than one Id for a member.** A CLI MAY accept more than one Id for the same member
   of a Collection, such as a unique prefix of its full Id.

This Specification places no requirement on how a CLI uses its environment, working
directory or configuration; section 5 binds the CLI gateway instead.

Guidance for CLI authors:

- Anything an operator might want to permit separately SHOULD be its own Action, not a Flag
  value: `delivery 3f2a archive`, not `delivery 3f2a update --state=archived`.
- Whoever the Caller acts as SHOULD be given by an Id in the Path, not by a Flag:
  `inbox bob message list`, not `inbox list --as=bob`; and
  `outbox alice message create --to=bob`, not `message create --from=alice --to=bob`. A
  decision made on the Path then covers it without reading any Flag.
- A Collection SHOULD be named with a singular noun.
- A CLI SHOULD NOT accept more than one Id for a member (item 7) in any Collection whose
  members a policy is expected to name (section 6.3).

## 5. The CLI gateway

A CLI gateway conforms when it meets every MUST in this section.

1. It MUST parse a command line by section 3 and MUST refuse one that does not conform.
2. It MUST NOT use a Schema, or any other knowledge of the CLI, to parse.
3. It MUST attribute each command line to a Principal that the command line did not supply.
4. It MUST make the whole Request available to the decision: the Principal, which CLI the
   command line is for, and the parse result (section 3.3). How it learns which CLI a
   command line is for, and how the decision is made, are outside this Specification.
5. When it runs a command line, it MUST pass the tokens to the CLI unchanged.
6. It MUST run the CLI with an environment, working directory and configuration that the
   Caller did not choose.
7. It MAY hold a Schema for a CLI and refuse a conforming command line the Schema does not
   describe. A Schema MUST NOT change the parse, and MUST NOT cause a command line to be run
   that would otherwise be refused. The Schema format is not yet defined (racli-q1m).

## 6. Security considerations

### 6.1 What RACLI assumes

The Caller is untrusted: for example an AI agent that has read attacker-controlled text and
will try any command line that gains it access. The CLI and the CLI gateway are trusted and
conform; sections 6.2 to 6.5 hold only then.

### 6.2 A format enforces nothing by itself

RACLI makes a command line checkable. It does not make the check unavoidable. If the Caller
can run the CLI directly, or reach what the CLI reaches by another route (its database file,
its server), a CLI gateway decides nothing. A deployment has to make the CLI gateway the
only route, for instance by running the CLI as an operating-system user the Caller is not.
How is outside this Specification.

### 6.3 A CLI gateway sees Ids, not members

A CLI gateway cannot look inside the CLI's data, so it has each Id only as written. Where a
CLI accepts two Ids for one member, the same Resource reaches the CLI gateway as two
different Paths. A decision made on a parent is unaffected, because containment (section 4,
item 2) keeps both Ids inside that parent. A decision that names the member is not: a policy
that refuses `inbox payments` does not refuse a shorter Id the CLI takes for `payments`.
Hence the guidance in section 4 against a second Id wherever a policy is expected to name
members.

### 6.4 Standard input is not part of the Request

A decision can depend on Flags, so it can limit who a message is sent to when the recipients
are Flags. Standard input is not in the Request, so a decision cannot limit what a body read
from standard input says.

### 6.5 Literal values keep the CLI from being a confused deputy

Behind a CLI gateway the CLI usually runs with rights the Caller lacks. A Flag value the CLI
opened as a file would let the Caller read whatever the CLI can read; section 4, item 3
forbids it.

### 6.6 What a CLI gateway cannot verify

Section 4 binds the CLI, and nothing in a command line shows whether a CLI keeps to it. A
CLI gateway in front of a CLI that breaks containment, or reads Flag values as file paths,
gives none of the assurances above.
