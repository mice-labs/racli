# URCL Schema format

Status: draft. No tool has been built against this format yet.

## 1. Introduction

A Schema describes command lines for one CLI. The Specification ([`SPEC.md`](SPEC.md)) gives
every conforming command line one Parse without any knowledge of the CLI; a Schema adds that
knowledge. It says which Collections, Actions and Flags the CLI has, and so which Segments of
a Path are Collections and which are Ids, and, for each Action, what some of its exit
statuses mean and what standard output holds in each Format it offers. A Schema can be used
by a CLI, a CLI gateway included, to refuse command lines it does not describe, to document
a CLI, and to generate code that builds or checks its command lines. A Schema takes no part
in finding the Parse (Specification, section 3.2).

This document defines three things:

- what a Schema document is (sections 2 to 4);
- when a Schema conforms (section 5);
- which command lines a conforming Schema describes, and which of their Segments it says are
  Collections and which Ids (section 6).

It binds no program. A Schema is not bound either: it conforms or it does not, for a given
state of the documents its references identify (section 5). Who writes a Schema, how a
program obtains one, and when a program reads or checks one are outside this document. Any
CLI may refuse a command line, so refusing by a Schema needs no rule of its own; the exit
status a CLI refuses with is set by the Specification (section 4).

A Schema covers the command line and what an Action prints: the meaning of an exit status
(section 3.4) and the Shape of standard output for one Format and one exit status
(section 3.8). It says nothing about standard input or standard error. A Schema does not say
what an Action does: no Action is marked as leaving Resources unchanged, and none is built
in, `help` and `version` included.

Capitalised terms are defined in [`GLOSSARY.md`](GLOSSARY.md). In this document a field is one
name and value pair of a JSON object.

## 2. The document

A Schema is a JSON text (RFC 8259) encoded in UTF-8. A Schema can be written in another
notation, such as YAML, and converted; this document defines only the JSON form.

The Schema is a tree of nodes, each a JSON object. There are five kinds of node: a Collection
node, a Member node, an Id node, an Action node and a Flag node. The root of the tree is a
Collection node. Section 3 gives the fields each kind can have. A node has no field that says
which kind it is: its position in the tree decides.

A status entry, a format entry (section 3.4) and a Shape (section 3.8) are not nodes, though
an Action node holds them.

Where this document compares two strings of a Schema, or calls two field names the same, it
compares them after JSON unescaping, code point by code point.

## 3. The tree

In the tables below, a map is a JSON object whose field names are chosen by the Schema's
author and whose values are nodes of one kind. `statuses`, `output` and `shapes`
(section 3.4) are not maps in this sense: their values are not nodes. A field marked required
is present in every node of that kind; any other field can be left out.

### 3.1 The root

The root is a Collection node (section 3.2). It stands for the CLI itself, the outermost
Collection and the Resource an empty Path names. Its `actions` are those taken on the CLI
itself, and its `collections` or `member` say what the first Segment of a Path is. Beside the
fields of a Collection node, the root has these:

| Field | Value | |
|---|---|---|
| `urcl-schema` | the string `"0.1"`, the version of this format | required |
| `cli` | a non-empty string, the CLI's name | required |
| `version` | a string, the CLI's own version, in whatever form the CLI uses | |
| `definitions` | a JSON object | |

No other Collection node has these four fields.

`definitions` is a place to keep values that references point to (section 4), Shapes and the
values a Shape's `$ref` points to included. Its contents are not part of the tree. Rule 1 of
section 5 applies to all of them; any other rule applies to a value only where a reference
in the tree brings it in, or where a `$ref` in a Shape reaches it (section 3.8).

### 3.2 A Collection node

| Field | Value |
|---|---|
| `description` | a string |
| `actions` | a map of Action nodes, by Action, for Actions taken on the whole Collection |
| `collections` | a map of Collection nodes, by Collection name, for the Collections directly inside this one |
| `member` | a Member node |

A Collection node has `collections` or `member` or neither, and never both. The Segment after
a Collection is therefore a Collection name or an Id, decided by the Schema alone
([ADR 0002](docs/adr/0002-a-collection-holds-collections-or-members.md)).

### 3.3 A Member node and its Id node

A Member node stands for every Member of its Collection alike. A Schema cannot give one
Member an Action or a Collection that another lacks.

| Field | Value | |
|---|---|---|
| `id` | an Id node | required |
| `actions` | a map of Action nodes, by Action, for Actions taken on one Member | |
| `collections` | a map of Collection nodes, by Collection name, for the Collections inside a Member | |

An Id node stands for the Segment that picks the Member out.

| Field | Value | |
|---|---|---|
| `label` | a string, the Label of the Ids at this position, such as `owner` | required |
| `type` | a type (section 3.6) | required |
| `values` | the values of an `enum` (section 3.6) | |
| `description` | a string | |

From the root down to any node, no two Id nodes have the same `label`. The same `label` can
appear on different branches of the tree.

### 3.4 An Action node

| Field | Value |
|---|---|
| `description` | a string |
| `flags` | a map of Flag nodes, by Flag name |
| `statuses` | a JSON object of status entries, by exit status key (section 3.6) |
| `output` | a JSON object of format entries, by Format |

`statuses` says what some exit statuses of the Action mean. Each of its fields is named by an
exit status key, and its value is a status entry, a JSON object with one field:

| Field | Value | |
|---|---|---|
| `description` | a string, what the exit status means for this Action | required |

A status left out of `statuses` is not described: `statuses` is not a complete list of the
statuses the Action exits with. A conforming CLI never exits with 7 to 63 (Specification,
section 4), so an entry under one of them describes nothing yet.

`output` lists the Formats the Action offers. Each of its fields is named by a Format, a
non-empty string compared with a token (section 3.6), and section 6 compares the value of the
`format` Flag with that name. Its value is a format entry, a JSON object with these fields:

| Field | Value |
|---|---|
| `description` | a string, what standard output holds in this Format |
| `shapes` | a JSON object of Shapes (section 3.8), by exit status key (section 3.6) |

The field names of `output` are the Formats the Action offers, and an Action node with no
`output` offers none. `format` is therefore implied: an Action node's `flags` never lists
`format` (section 5), and section 6 checks `format` against `output` instead, so `format`
cannot be marked required (urcl-ezr). This holds for `format` only, not for Reserved Flags in
general.

`statuses` and `shapes` need not list the same statuses. The Shapes an Action gives are
expected to describe the same data for every Format, as far as that Format can hold it, since
a CLI SHOULD write the same fields and values whichever Format is given
([`RESERVED-FLAGS.md`](RESERVED-FLAGS.md), section 3.1); for a Format of the CLI's own, that
data is read through what the CLI says its Shape means (section 3.8). The Shapes under
`json`, `yaml` and `toon` are expected to give the same reference (urcl-ezr). No conformance
rule checks that they agree, since whether two JSON Schemas agree cannot be checked in
general.
Nothing ties a Shape to the `retry-after` field of RESERVED-FLAGS.md, section 3.3. There is
no catch-all key for the statuses not listed, such as OpenAPI's `default`. A Schema says
nothing about standard output without `format` or about a stream of values, and has nothing
for a Format of the CLI's own, such as `csv`, beyond what any format entry has.

### 3.5 A Flag node

| Field | Value |
|---|---|
| `type` | a type (section 3.6) |
| `values` | the values of an `enum` (section 3.6) |
| `required` | `true` or `false`; `false` when left out |
| `repeatable` | `true` or `false`; `false` when left out |
| `description` | a string |

A Flag whose node has no `type` is given without a value, as `--urgent`. A Flag whose node
has a `type` is given with a value, as `--state=unread`. No Flag node gives a Flag both
forms.

A Schema states no default for a Flag and no rule that involves two Flags, such as "exactly
one of these".

### 3.6 Types

A type is one of four strings. It says which values an Id or a Flag value can have, over the
octets of the token as the Parse gives them.

| Type | Matches |
|---|---|
| `string` | any value, an empty one included |
| `int32` | an integer from -2147483648 to 2147483647, spelled as below |
| `int64` | an integer from -9223372036854775808 to 9223372036854775807, spelled as below |
| `enum` | a value equal to one of the strings in `values` |

An integer is spelled in ASCII with no sign but an optional leading `-`, and with no leading
zero. In ABNF (RFC 5234):

```
integer = "0" / ( [ "-" ] %x31-39 *DIGIT )
```

So `20`, `0` and `-5` match, and `007`, `+5`, `-0`, `1.0`, `2e3` and an empty value do not.
Each integer has exactly one spelling.

An exit status key is a string that spells an integer from 0 to 125 (Specification,
section 4) in this way, such as `"0"` or `"6"`; `"06"`, `"-1"` and `"126"` are not exit
status keys.

A string compared with a token holds no unpaired surrogate, which a JSON string can hold but
which has no UTF-8 encoding. A token or a value equals it when its octets equal the UTF-8
encoding of the string, octet for octet, with no normalisation.

A node has `values` when its `type` is `enum`, and only then. `values` is a JSON array of one
or more strings compared with a token, no two of them the same. A value matches when it
equals one of them.

A Segment is never empty and never starts with `-` (Specification, section 3.1), so as the
type of an Id node, an integer type matches no negative number and an `enum` matches no such
string.

### 3.7 Names and Labels

- An Action, a Flag name and a Label each match `name` in the Specification's grammar: a
  lowercase letter, then lowercase letters, digits and `-`.
- A Collection name is any string compared with a token (section 3.6) that is not empty and
  does not start with `-`. A Segment is that Collection when it equals the name.

### 3.8 A Shape

A Shape is a value in the `shapes` of a format entry (section 3.4). It is a JSON Schema,
draft 2020-12, embedded whole: a JSON object or a boolean. Nothing in sections 3 to 6 looks
inside a Shape except this section and rule 1 of section 5, which covers every document a
Shape's `$ref` identifies. A Shape is not part of the tree, so rule 6 of section 5 does not
limit it, and a reference (section 4) cannot stand for one; an Action node that holds Shapes
can still be given by a reference.

A Shape is read as JSON Schema 2020-12 whether or not it says so. JSON Schema allows
`$schema` only in the root of a schema resource, and a Shape with no `$id` is not one, so
`$schema` can appear in a Shape only beside an `$id`. There, any value other than
`https://json-schema.org/draft/2020-12/schema` makes the Schema not conform.

A `$ref` inside a Shape is JSON Schema's own, not a reference of section 4, and is resolved by
JSON Schema's rules. Its starting base URI is the URI of the document that holds the Shape,
as section 4 resolves a reference against the document that holds it. A Shape's `$ref` and a
reference in the tree written in the same file therefore point into the same document, and
`{ "$ref": "#/definitions/message-summary" }` gives Shapes a shared or recursive part. A
fragment in a Shape's `$ref` is a JSON Pointer evaluated from the root of the document that
holds the Shape, not from the Shape, as OpenAPI 3.1 resolves `#/components/schemas/...` in
its own document. That document need not be a JSON Schema, and JSON Schema does not define a
reference into a place it does not know to hold a schema, so this document defines it: the
value the pointer finds is read as a JSON Schema wherever it sits, `definitions` included.

A Shape that reaches the resolved tree through a reference keeps the base URI of the file it
was written in. A tool that copies referenced values into one document has to rewrite the
`$ref`s of the Shapes it moves.

This document states no rule for what JSON Schema already defines inside a Shape, such as
`$id`, `$anchor`, keywords beside `$ref`, or a Shape that refers to itself: they behave as
JSON Schema says, because a Shape is a JSON Schema whole.

A Shape conforms when it is a valid JSON Schema 2020-12, every `$ref` in it resolves to a
value that is a JSON Schema, and its `$schema`, where it has one, is as stated above.

A Shape says this: for a command line that reaches this Action with this Format, standard
output on this exit status holds exactly one document, and that document matches the Shape.
So under `json` and `yaml` a Shape forbids empty standard output for its exit status and
Format, where [`RESERVED-FLAGS.md`](RESERVED-FLAGS.md), section 3.3 alone allows it; this is
intended (urcl-ezr). Under `toon` empty standard output is the TOON document of the empty
object (that section), so there the Shape decides whether it is allowed: it is allowed where
the empty object matches the Shape. A Shape under 6 has the CLI print a document on every
rate limit, and whether that document must hold `retry-after` is for the Shape to say, with
`required`. An exit status with no key in `shapes`, and a format entry with no `shapes`, say
nothing about standard output, which may be empty.

A Shape under 2 or 3 covers only the refusals that reach the Action with a Format it offers,
such as a missing required Flag or an Id that picks out no Member. Where the Path names no
Resource by the Schema, where the Action is not one the Schema lists, or where `format`
itself is refused, no Shape applies. Where the format asked for is defined
([`RESERVED-FLAGS.md`](RESERVED-FLAGS.md), section 3.2), a refused `format` asks for a Format
that is no key of the Action's `output`, so although that section says standard output
should be in that format, the Schema gives no Shape for it.

Under `json` the document matched is the JSON value standard output holds. Under `yaml` and
`toon` it is the value the YAML or TOON document carries, which is the value `json` would
carry ([`RESERVED-FLAGS.md`](RESERVED-FLAGS.md), section 3.1), so a TOON number is matched as
the number it stands for, not as its spelling. Why empty standard output under `toon` is the
empty object where a Shape is given, and ambiguous where none is, is given in
[`RESERVED-FLAGS.md`](RESERVED-FLAGS.md), section 3.3.

For a Format of the CLI's own, such as `csv`, a Shape means what the CLI says it means; this
document defines no reading of such a Format as a value.

This document binds no program, so what follows is an expectation, not a rule. Where an
Action writes, on some exit status, a document a Caller is meant to parse, its Schema is
expected to give a Shape for that status. Where no Shape is given, a Caller expects no
document and reads the reason on standard error, where the Specification, section 4 has a CLI
give it.

## 4. References

Wherever the tree expects a node other than the root, a Schema can give a reference to one
instead. An object at such a position is a
reference when it has a `$ref` field. A reference has these fields and no other:

| Field | Value | |
|---|---|---|
| `$ref` | a string, a URI reference (RFC 3986) | required |
| `description` | a string; absent where the tree expects a Member node | |

`$ref` is resolved against the URI the document holding it was read from. It identifies a JSON
document: the same one, another file, or one at a URL. Its fragment, when it has one, is
percent-decoded as UTF-8 and is then a JSON Pointer in its string form (RFC 6901) to a value
inside that document; with no fragment, `$ref` identifies the whole document.

```
{ "$ref": "#/definitions/message" }
{ "$ref": "./message.json" }
{ "$ref": "shared.json#/flags/state" }
{ "$ref": "https://example.com/urcl/message.json" }
```

A reference resolves when its URI identifies a JSON document and its pointer finds a value in
it. That value is the referenced value. A referenced value can itself be a reference, which
is resolved in turn, against the URI of the document that holds it. A reference does not
resolve when:

- its fragment, once decoded, is not a JSON Pointer;
- its `$ref` is not a same-document reference and the document holding it was not read from
  a URI, so there is nothing to resolve it against;
- following it leads only to further references and never to a value that is not one, as
  with either of these two:

  ```
  "a": { "$ref": "#/definitions/b" },
  "b": { "$ref": "#/definitions/a" }
  ```

The resolved tree is the Schema's tree with every reference replaced by its referenced value.
Where the reference has a `description`, it replaces the `description` of the referenced
value. Nothing else about a referenced value can be changed where it is used.

A reference cannot stand for the root, for a map, or for anything that is not a node. A
`$ref` inside a Shape is not a reference in this sense (section 3.8).

A document that a reference identifies need not be a Schema. Only the referenced values, and
what they contain, become part of the resolved tree.

## 5. Conformance

A Schema conforms when all of these hold:

1. It is a JSON text encoded in UTF-8, and so is every document that a reference in its tree,
   or a `$ref` in one of its Shapes, identifies. In none of them does an object have two
   fields with the same name.
2. Every reference in its tree, and every reference reached through a referenced value, has
   the form section 4 gives: a `$ref` that is a string, a `description` only where section 4
   allows one and only as a string, and no other field.
3. Every such reference resolves (section 4).
4. In the resolved tree, every node has the fields section 3 requires of its kind, has no
   field section 3 does not list for its kind, and gives each field a value of the form
   section 3 states. The kind is the one its position expects, whether the node was written in
   place or came from a reference.
5. In the resolved tree:
   - every Action, Flag name, Label and Collection name follows section 3.7;
   - no Collection node has both `collections` and `member` (section 3.2);
   - from the root down to any node, no two Id nodes have the same `label` (section 3.3);
   - a node has `values` exactly when its `type` is `enum`, and its `values` are as
     section 3.6 states;
   - no Action node's `flags` has the Flag name `format` (section 3.4).
6. The resolved tree is finite: no reference is reached again from inside its own referenced
   value. This limits only the tree. Values under `definitions` that the tree does not use
   can refer to each other in a cycle.
7. In the resolved tree, every status entry and every format entry has the fields section 3.4
   requires of it, has no other field, and gives each field a value of the form section 3.4
   states. Every field name of `statuses` and of `shapes` is an exit status key, and every
   field name of `output` is a non-empty string compared with a token (section 3.6).
8. Every Shape in the resolved tree conforms as section 3.8 states.

A reference, or a `$ref` in a Shape, can point outside the Schema's own document, so whether
a Schema conforms depends on the documents these identify as they are when they are
resolved. A Schema whose references and Shapes all point into its own document depends on
nothing else.

## 6. What a Schema describes

A conforming Schema describes a conforming command line exactly when the procedure below, run
on the Parse of that command line (Specification, section 3.3), does not fail. A Schema that
does not conform describes nothing, and a command line that does not conform is described by
no Schema.

The procedure walks the resolved tree. Where a step looks in a node's `actions`,
`collections`, `flags` or `output` and the node has no such field, it finds nothing there.

1. Start at the root.
2. Take the Segments of the Path in order. For each:
   - at a Member node, or at a Collection node whose fields include `collections`, fail
     unless the node's `collections` has a Collection name equal to the Segment; move to that
     Collection node. The Segment is a Collection;
   - at a Collection node whose fields include `member`, fail unless the Segment matches the
     `type` of the Member node's Id node; move to the Member node. The Segment is an Id, and
     its Label is that Id node's `label`;
   - at a Collection node with neither field, fail.
3. Fail unless the `actions` of the node reached has the Action of the Parse.
4. For each Flag name in the Parse other than `format`, fail unless that Action node's
   `flags` has it. Then:
   - fail if the name has more than one occurrence and the Flag node's `repeatable` is not
     `true`;
   - where the Flag node has no `type`, fail if any occurrence has a value;
   - where the Flag node has a `type`, fail if any occurrence has no value, or has a value
     that does not match the type.

   Where the Parse has `format`, fail unless it has exactly one occurrence, with a value
   equal to a field name of the Action node's `output` (section 3.4). A CLI that refuses by
   a Schema therefore exits with 2 here, as
   [`RESERVED-FLAGS.md`](RESERVED-FLAGS.md), section 3.2 requires of every refusal of
   `format`.
5. Fail if the Action node's `flags` has a Flag node whose `required` is `true` and whose
   Flag name is not in the Parse.

The Schema describes everything it lists and nothing else: a Collection, an Action, a Flag or
a Format the Schema does not list is not described, whatever the CLI itself accepts.

Step 2 is also what the Schema says each Segment of a described command line is: a
Collection, or an Id with its Label, and never both. A `description`, `statuses` and the
`shapes` of a format entry take no part in the procedure, so two conforming Schemas that
differ only in these describe the same command lines.

## 7. Example

```json
{
  "urcl-schema": "0.1",
  "cli": "snailbox",
  "description": "Sends and lists mail.",
  "actions": { "help": {}, "version": {} },
  "collections": {
    "inbox": {
      "actions": { "help": {} },
      "member": {
        "id": { "label": "owner", "type": "string", "description": "Whose inbox." },
        "collections": {
          "message": {
            "$ref": "#/definitions/message",
            "description": "The messages delivered to this inbox."
          }
        }
      }
    },
    "outbox": {
      "member": {
        "id": { "label": "sender", "type": "string" },
        "collections": {
          "message": {
            "actions": {
              "create": {
                "flags": {
                  "to": {
                    "type": "string",
                    "required": true,
                    "repeatable": true,
                    "description": "The Id of a recipient's inbox."
                  },
                  "subject": { "type": "string" },
                  "urgent": {}
                }
              }
            }
          }
        }
      }
    }
  },
  "definitions": {
    "message": {
      "actions": {
        "list": {
          "flags": {
            "state": { "type": "enum", "values": ["unread", "read"] },
            "limit": { "type": "int32" }
          },
          "statuses": {
            "0": { "description": "The messages were listed." },
            "6": { "description": "Too many lists in the last minute." }
          },
          "output": {
            "json": {
              "shapes": {
                "0": {
                  "type": "array",
                  "items": { "$ref": "#/definitions/message-summary" }
                },
                "6": {
                  "type": "object",
                  "properties": {
                    "retry-after": { "type": "string", "format": "duration" }
                  },
                  "required": ["retry-after"]
                }
              }
            },
            "csv": { "description": "One row per message: id, from, subject." }
          }
        }
      },
      "member": {
        "id": { "label": "message-id", "type": "string" },
        "actions": {
          "show": {
            "output": {
              "json": {
                "shapes": { "0": { "$ref": "#/definitions/message-summary" } }
              }
            }
          }
        }
      }
    },
    "message-summary": {
      "type": "object",
      "properties": {
        "id": { "type": "string" },
        "from": { "type": "string" },
        "subject": { "type": "string" }
      },
      "required": ["id", "from"]
    }
  }
}
```

The Action `list` offers the Formats `json` and `csv`, and `show` offers `json`. Both give
the Shape kept under `definitions` as `message-summary`, `list` once for each message. On
exit status 6, `list` under `json` prints an object with `retry-after`, as
[`RESERVED-FLAGS.md`](RESERVED-FLAGS.md), section 3.3 advises. `outbox alice message create`
offers no Format.

Described:

| Command line | What the Segments are |
|---|---|
| `help` | (empty Path) |
| `inbox help` | Collection |
| `inbox bob message list --state=unread --limit=5` | Collection, Id `owner`, Collection |
| `inbox bob message list --state=unread --format=json` | Collection, Id `owner`, Collection |
| `inbox bob message list --format=csv` | Collection, Id `owner`, Collection |
| `inbox bob message 3f2a show` | Collection, Id `owner`, Collection, Id `message-id` |
| `outbox alice message create --to=bob --to=carol --subject=hi --urgent` | Collection, Id `sender`, Collection |

Not described:

| Command line | Why |
|---|---|
| `inbox bob help` | the Member node of `inbox` lists no Action `help` |
| `inbox bob message list --state=archived` | `archived` is not one of the `values` of `state` |
| `outbox alice message create --to=bob --urgent=yes` | `urgent` has no `type`, so it takes no value |
| `inbox bob message list --limit` | `limit` has a `type`, so it takes a value |
| `inbox bob message list --limit=007` | `007` is not the spelling of an integer |
| `inbox bob message list --verbose` | `list` lists no Flag `verbose` |
| `inbox bob message list --format=yaml` | `yaml` is not a field name of the `output` of `list` |
| `inbox bob message list --format=json --format=csv` | `format` is given more than once |
| `outbox alice message create --to=bob --format=json` | `create` has no `output`, so it offers no Format |
| `outbox alice message create --subject=hi` | `to` is required |
| `outbox alice message create --to=bob --subject=a --subject=b` | `subject` is not repeatable |
| `cloud aws sqs MyQueue describe` | the root lists no Collection `cloud` |
| `--help` | the command line does not conform |

## 8. Security considerations

This section gives advice and adds no rule.

### 8.1 Resolving a reference reads a file or a URL

A reference can name a file or a URL (section 4). Whatever program resolves it reads that
file or fetches that URL with its own rights, which the author of the Schema may lack: a
Schema can point a reference at a file only the program can read, or at an address only the
program can reach. And whoever controls a document that a Schema refers to controls that part
of the Schema.

A program avoids both by resolving a Schema's references ahead of time, from locations its
operator chose, and not while it handles command lines: for a CLI gateway, when it is built
or configured.

A `$ref` inside a Shape reads a file or fetches a URL just as a reference does, and the same
advice applies to it (section 3.8). A tool checks a Shape in place, with the whole document
that holds it loaded as the resource: a JSON Schema validator handed the Shape alone cannot
resolve a `$ref` that points into the rest of that document.

### 8.2 A Schema is not checked against its CLI

Whether a Schema conforms depends on its own document and the documents its references
identify (section 5), and not on the CLI. Nothing in them shows whether the CLI reads a
command line the way the Schema does. What a Schema says a Segment is holds only
where the CLI reads that Segment the same way, as section 6.3 of the Specification says of
the CLI's other duties.

The same holds for what a Schema says an Action prints. A Caller cannot rely on a Shape or on
the `description` of a status entry more than on the rest of the Schema. A CLI gateway may
check what the CLI behind it prints against a Shape, but nothing requires it to.
