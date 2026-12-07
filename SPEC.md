# RACLI: Resource-Action Command Line Interface

Status: draft. No CLI gateway has been built against this Specification yet.

## 1. Introduction

A REST service can sit behind a gateway that decides who may do what, because every request
has the same shape: a method and a resource identifier. A command line has no such shape.
What `tool a b --c d` means depends on the program, so a rule written against raw arguments
has to guess, and a caller who wants to get past the rule looks for the guess that is wrong.

RACLI is a convention that gives a command line one shape: a Path that names a Resource, an
Action taken on it, and Flags. A program that knows only this Specification can then say
which Resource a command line names and which Action it takes, for any conforming CLI.

This Specification defines the format of a command line and what a CLI and a CLI gateway
must do for that format to be relied on. It does not define a policy notation, how a
decision is made, how a Principal is verified, or the format of a Schema.

The terms Resource, Collection, Id, Path, Action, Flag, CLI gateway, Principal and Schema
are defined in [`GLOSSARY.md`](GLOSSARY.md).

## 2. Requirement words

The key words MUST, MUST NOT, SHOULD, SHOULD NOT and MAY are to be interpreted as described
in RFC 2119 and RFC 8174 when, and only when, they appear in capitals.

Each rule names the party it binds: a command line, a CLI, or a CLI gateway.

## 3. The command line

A command line is the sequence of argument tokens given to a CLI, not counting the token
that names the program. A token is a sequence of octets, as the operating system hands it to
the program; this Specification says nothing about how a shell produces tokens.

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

- A Path MAY be empty. An empty Path names the CLI itself.
- An Id is never empty and never starts with `-`. It is otherwise unrestricted.
- A Flag's value is everything after the first `=` in its token. It MAY be empty, and
  `--name=` (an empty value) is distinct from `--name` (no value).
- A Flag name MAY appear more than once.
- There is no single-dash form, no bundling of Flags, and no bare `--`.

### 3.2 Parsing

A command line is parsed as follows. A command line that fails any step does not conform.

1. Take the longest run of leading tokens that do not start with `-`. These are the
   positional tokens; every token after them is a Flag token.
2. There MUST be at least one positional token. The last one is the Action and MUST match
   `name`.
3. The positional tokens before the Action are the Path. Counting from one, each
   odd-numbered token is a Collection and MUST match `name`; each even-numbered token is an
   Id and MUST NOT be empty.
4. Each Flag token MUST match `flag`.

Every command line has at most one parse, and finding it needs nothing but the tokens: no
knowledge of the CLI, and no Schema.

### 3.3 Parse result

The parse of a conforming command line is:

- the **Path**: the Collections and Ids, in order;
- the **Action**;
- the **Flags**: for each name, in order of first appearance, the list of its occurrences in
  order, each occurrence being either a value or no value.

Ids and values are compared octet for octet. Nothing else is part of the parse: not standard
input, not the environment, not the working directory, not any file.

### 3.4 Examples

Conforming:

| Command line (after the program name) | Path | Action | Flags |
|---|---|---|---|
| `help` | (empty) | `help` | |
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
| `inbox bob message list --state unread` | `unread` is not a Flag token |
| `inbox list -v` | `-v` is not a Flag token |
| `inbox --json list` | a token after a Flag that is not a Flag |
| `Inbox list` | `Inbox` does not match `name` |
| `inbox bob message show -- 3f2a` | bare `--` |

## 4. The CLI

A CLI conforms when it meets every MUST in this section.

1. **Agreement with the parse.** A CLI MUST treat a conforming command line as acting on the
   Resource its Path names, with the Action and Flags of its parse (section 3.3). It MUST
   NOT give a conforming command line any other reading.
2. **Containment.** A CLI MUST act only on the Resource the Path names, and MUST reach a
   Resource nested in another only when it really is inside that parent.
   `inbox bob message 3f2a show` fails when `3f2a` is not in bob's `inbox`, however `3f2a`
   is spelled.
3. **Literal values.** A CLI MUST treat a Flag value as data. It MUST NOT treat a value as a
   reference to something it then reads on the caller's behalf, such as a file path or a
   URL. Input too large or too awkward for a Flag is read from standard input.
4. **Reach.** Every operation a CLI offers that reads or changes a Resource MUST be
   available through a conforming command line.
5. **Other forms.** A CLI MAY also accept command lines that do not conform, such as
   `--help`. Section 5 makes those unavailable through a CLI gateway.
6. **Actions.** A CLI chooses its own Actions. This Specification reserves none and gives
   none a meaning; no Action, `list` and `show` included, is defined to be free of effects.

Guidance for CLI authors:

- Anything an operator might want to permit separately SHOULD be its own Action, not a Flag
  value: `delivery 3f2a archive`, not `delivery 3f2a update --state=archived`.
- A name the caller acts as SHOULD be an Id in the Path, not a Flag: `inbox bob message
  list`, not `inbox list --as=bob`. A Flag is something a caller chooses; a Path is
  something a decision is made on.
- A Collection name SHOULD be a singular noun.
- A CLI MAY accept more than one spelling for an Id, such as a unique prefix. It SHOULD NOT
  do so for an Id at any level of the Path that a policy is expected to name (section 6.3).

## 5. The CLI gateway

A CLI gateway conforms when it meets every MUST in this section.

1. It MUST parse a command line by section 3.2 and MUST refuse one that does not conform.
2. It MUST NOT use a Schema, or any other knowledge of the CLI, to parse.
3. It MUST attribute each command line to a Principal that the command line did not supply.
4. It MUST base its decision on the request only: the Principal, which CLI the command line
   is for, and the parse result (section 3.3). How it learns which CLI a command line is
   for, and how the decision is made, are outside this Specification.
5. When it runs a command, it MUST pass the tokens to the CLI unchanged.
6. It MUST run the CLI with an environment, working directory and configuration that the
   caller did not choose.
7. It MAY hold a Schema for a CLI and refuse a conforming command line the Schema does not
   describe. A Schema MUST NOT cause it to run a command line it would otherwise refuse, or
   change the parse. The Schema format is not yet defined (racli-q1m).

## 6. Security considerations

### 6.1 What RACLI assumes

The caller is untrusted: for example an AI agent that has read attacker-controlled text and
will try any command line that gains it access. The CLI and the CLI gateway are trusted.

### 6.2 A format enforces nothing by itself

RACLI makes a command line checkable. It does not make the check unavoidable. If the caller
can run the CLI directly, or reach what the CLI reaches by another route (its database file,
its server), a CLI gateway decides nothing. A deployment has to make the CLI gateway the
only route, for instance by running the CLI as an operating-system user the caller is not.
How is outside this Specification.

### 6.3 A CLI gateway sees spellings, not Resources

A CLI gateway cannot look inside the CLI's data, so it compares each Id as written. Where a
CLI accepts two spellings for one Id, the same Resource reaches the CLI gateway as two
different Paths. A decision made on a parent is unaffected, because containment (section 4,
rule 2) keeps every spelling inside that parent. A decision that names the Id itself is not:
a rule refusing `inbox payments` does not fire for a shorter spelling the CLI resolves to
`payments`. Hence the guidance in section 4 to keep Ids exact wherever a policy is expected
to name them.

### 6.4 Standard input is not part of the request

A decision can depend on Flags, so it can limit who a message is sent to when the recipients
are Flags. It cannot depend on standard input, so it cannot limit what a body read from
standard input says.

### 6.5 Rule 3 of section 4 is what keeps the CLI from being a confused deputy

Behind a CLI gateway the CLI usually runs with rights the caller lacks. A Flag value the CLI
opened as a file would let the caller read whatever the CLI can read.

### 6.6 What a CLI gateway cannot verify

Section 4 binds the CLI, and nothing in a command line shows whether a CLI keeps to it. A
CLI gateway in front of a CLI that breaks containment, or reads Flag values as file paths,
gives none of the assurances above.
