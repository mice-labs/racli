# URCL: Uniform Resource Command Line

Status: draft. No CLI has been built against this Specification yet.

## 1. Introduction

Every HTTP request has the same shape: a method and a resource identifier. A program that
knows only HTTP can say which resource a request names and what it does to it, whatever the
service. A command line has no such shape. What `tool a b --c d` means depends on the
program, so a program reading the raw tokens has to guess.

URCL is a convention that gives a command line one shape: a Path that names a Resource, an
Action taken on it, and Flags. A program that knows only this Specification can then say
which Resource a command line names and which Action it takes, whatever the CLI: it finds
the Path, Action and Flags of a conforming command line, and for a conforming CLI
(section 4) the Path names a Resource the command line acts on. URCL also gives a CLI one
way of answering, so that such a program can say from the exit status of a conforming CLI
whether a command line was carried out, and, where the Action offers a format it can parse,
can ask for output in that format.

Deciding who may run a command line is one thing this makes possible. It is for a layer
built on URCL to define, as OAuth is built on HTTP, and not for this Specification.

This Specification defines the format of a command line, what a CLI must do for that format
to be relied on, and the exit statuses a CLI answers with; a CLI gateway is a CLI
(section 5). The Reserved Flags are defined in [`RESERVED-FLAGS.md`](RESERVED-FLAGS.md), and
the format of a Schema separately, in [`SCHEMA.md`](SCHEMA.md).

Capitalised terms are defined in [`GLOSSARY.md`](GLOSSARY.md).

## 2. Requirement words

The key words MUST, MUST NOT, SHOULD, SHOULD NOT and MAY are to be interpreted as described
in RFC 2119 and RFC 8174 when, and only when, they appear in capitals.

Each requirement binds a CLI, a CLI gateway included. A command line is not bound: it
conforms or it does not.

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
| `inbox bob message list --state=unread --format=json` | `inbox bob message` | `list` | `state`: [`unread`], `format`: [`json`] |
| `inbox bob message 3f2a show` | `inbox bob message 3f2a` | `show` | |
| `outbox alice message create --to=bob --to=carol --subject=hi --urgent` | `outbox alice message` | `create` | `to`: [`bob`, `carol`], `subject`: [`hi`], `urgent`: [no value] |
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
| `inbox --format=json list` | `list` comes after a Flag and does not match `flag` |
| `inbox bob message show -- 3f2a` | neither `--` nor `3f2a` matches `flag` |

## 4. The CLI

A CLI conforms when it meets every MUST in this section.

1. **Agreement with the Parse.** A CLI MUST read a conforming command line as its Parse
   gives it (section 3.3): the Path names a Resource, the Action is what is done to it, and
   the Flags are as parsed. Which Segments are Collections and which are Ids, and which
   Member of a Collection an Id picks out, is for the CLI to say.
2. **Containment.** A CLI MUST treat each Resource a Path passes through as bounding the
   next: `inbox bob message 3f2a show` is refused when bob's `inbox` has no Member with the
   Id `3f2a`. A CLI MUST NOT read or change a Resource outside the one the Path names
   unless a Flag value gives that Resource's Id, as `--to=bob` gives the Id of the `inbox`
   that `outbox alice message create --to=bob` adds to.
3. **Literal values.** A CLI MUST NOT treat a Flag value as the location of something
   outside its own Resources that it then reads, such as a file path or a URL. A value MAY
   be the Id of one of the CLI's Resources, as in `--to=bob`. A CLI that takes input too
   large for a Flag value SHOULD read it from standard input.
4. **Reach.** Everything a CLI lets a Caller read or change in a Resource MUST be available
   through a conforming command line.
5. **Other forms.** A CLI MAY also accept command lines that do not conform, such as
   `--help`. A program that knows only this Specification finds no Parse in them.
6. **Actions.** A CLI chooses its own Actions. This Specification reserves none and gives
   none a meaning: no Action, `list` and `show` included, is defined to leave Resources
   unchanged. `help` and `version`, where a CLI offers them, are Actions like any other
   (`snailbox help`, `snailbox inbox help`, `snailbox version`).
7. **More than one Id for a Member.** A CLI MAY accept more than one Id for the same Member
   of a Collection, such as a unique prefix of its full Id, in a Path or in a Flag value.
8. **Reserved Flags.** A CLI MUST NOT give a Reserved Flag any meaning other than the one
   [`RESERVED-FLAGS.md`](RESERVED-FLAGS.md) gives it.
9. **Keeping to the Reserved Flags.** A CLI MUST keep to every requirement of
   [`RESERVED-FLAGS.md`](RESERVED-FLAGS.md).
10. **Exit status.** A CLI MUST end a command line with an exit status that has the meaning
    the list below gives it, and MUST keep to the rules that follow the list.

The exit statuses:

- **0**: succeeded.
- **1**: failed, with nothing more said.
- **2**: refused: the command line does not conform, or its Action or Flags are not ones the
  Resource its Path names takes, such as an unknown Action, an unknown Flag, or a Flag value
  that is of the wrong form or missing, and every refusal of `format`
  ([`RESERVED-FLAGS.md`](RESERVED-FLAGS.md), section 3.2). This holds whether or not the CLI
  refuses by a Schema.
- **3**: refused: the Path names no Resource, as with an unknown Collection, an Id of the
  wrong form, or an Id that picks out no Member. A CLI MAY exit with 3 where it would exit
  with 4 or 5, to hide that a Resource exists from a Caller that may not know of it, as HTTP
  allows 404 in place of 403. 3 then means the Path names no Resource that this Caller may
  know about. A CLI that hides a Resource this way MUST exit with 3 for it whatever the
  Action and Flags are, and MUST NOT give the Resource away on standard error.
- **4**: refused: the Caller is not identified.
- **5**: refused: the Caller is not permitted.
- **6**: refused: the Caller is rate limited.
- **7 to 63**: kept for URCL. A CLI MUST NOT exit with any of them.
- **64 to 125**: failed, with the meaning the CLI gives each.
- **126 to 255**: a CLI MUST NOT choose any of them. A Caller treats them as 1, and a
  Caller that gets no exit status at all is in the same position as after 1.

The rules:

- A CLI MUST NOT exit with 2 to 6 unless it is sure that no Resource was changed. 1 and 64
  to 125 promise nothing about whether a Resource was changed. An Action carried out only in
  part has no exit status of its own: it exits with 1 or with one of 64 to 125 (urcl-ezr).
- The Path is judged first: where it names no Resource, the exit status is 3 whatever the
  Action and Flags are. So 2 on a conforming command line means that the Path names a
  Resource.
- A CLI that refuses by a Schema follows the same split. Where the procedure of
  [`SCHEMA.md`](SCHEMA.md), section 6 fails at step 2, the exit status is 3; where it fails
  at step 3, 4 or 5, it is 2. A 3 then means that the Path names no Resource through this
  CLI.
- No exit status stands for a refusal other than those of 2 to 6.
- For every exit status other than 0, a CLI SHOULD give the reason in words on standard
  error, in a form this Specification does not define.

This Specification places no requirement on how a CLI uses its environment, working
directory or configuration.

A program that knows only this Specification can read the Path and the Action of a command
line, but not what a Flag means. So what such a program needs to tell apart belongs in the
Path and the Action. Guidance for CLI authors:

- Anything a program outside the CLI might need to tell apart SHOULD be its own Action, not
  a Flag value: `delivery 3f2a archive`, not `delivery 3f2a update --state=archived`.
- Whoever the Caller acts as SHOULD be given by an Id in the Path, not by a Flag:
  `inbox bob message list`, not `inbox list --as=bob`; and
  `outbox alice message create --to=bob`, not `message create --from=alice --to=bob`. A
  program that reads only the Path then sees it.
- At any one position in a Path a CLI SHOULD accept either Collections or Ids, not both, so
  that `user admin show` cannot mean both the Member `admin` and a Collection `admin`. A
  conforming Schema reads each position one way ([`SCHEMA.md`](SCHEMA.md), section 3.2), so
  for a CLI that accepts both, no conforming Schema describes both readings.
- A Collection SHOULD be named with a singular noun.
- A CLI SHOULD NOT accept more than one Id for a Member (item 7) wherever a program outside
  the CLI is expected to name that Member, in a Path or in a Flag value: such a program has
  each Id only as written, so two Ids for one Member reach it as two different texts.

## 5. The CLI gateway

A CLI gateway is another CLI in front of a CLI, as an HTTP gateway is another server in
front of a server. It MAY change the tokens it passes on, and what the CLI behind it prints
and exits with. It is a CLI, so all of section 4 binds it for the Resources it gives access
to, whether it meets those duties itself or relies on the CLI behind it. A conforming CLI
gateway can therefore stand in front of a CLI that does not conform.

## 6. Security considerations

### 6.1 What URCL assumes

The Caller is untrusted: for example an AI model that has read attacker-controlled text and
will try any command line it is led to. A CLI, a CLI gateway included, is trusted, and
section 6.2 assumes that it conforms.

### 6.2 Literal values keep the CLI from being a confused deputy

A CLI can run with rights its Caller lacks, as when it stands behind a CLI gateway. A Flag
value the CLI opened as a file would let the Caller read whatever the CLI can read; section
4, item 3 forbids it.

### 6.3 Nothing in a command line shows whether a CLI conforms

Section 4 binds every CLI, and nothing in a command line shows whether a CLI keeps to it. A
CLI gateway is no exception: in front of a CLI that breaks containment, or reads Flag values
as file paths, a CLI gateway conforms only if it keeps to section 4 itself, and a program
that sees only the command line cannot tell whether it does. Where a CLI does not conform,
the Path of a conforming command line need not name the Resource it acts on, and section 6.2
no longer holds.
