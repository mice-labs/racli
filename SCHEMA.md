# URCL Schema format

Status: draft. No tool has been built against this format yet.

## 1. Introduction

A Schema describes command lines for one CLI. The Specification ([`SPEC.md`](SPEC.md)) gives
every conforming command line one Parse without any knowledge of the CLI; a Schema adds that
knowledge. It says which Collections, Actions and Flags the CLI has, and so which Segments of
a Path are Collections and which are Ids. A Schema can be used by a CLI, a CLI gateway
included, to refuse command lines it does not describe, to document a CLI, and to generate
code that builds or checks its command lines. A Schema takes no part in finding the Parse
(Specification, section 3.2).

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

A Schema covers the command line only. It says nothing about standard input. How a Schema
describes what an Action prints is left for a later version (urcl-ezr); the Reserved Flag
`format` is an ordinary Flag in a Schema ([`RESERVED-FLAGS.md`](RESERVED-FLAGS.md)). A
Schema does not say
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

Where this document compares two strings of a Schema, or calls two field names the same, it
compares them after JSON unescaping, code point by code point.

## 3. The tree

In the tables below, a map is a JSON object whose field names are chosen by the Schema's
author and whose values are nodes of one kind. A field marked required is present in every
node of that kind; any other field can be left out.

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

`definitions` is a place to keep values that references point to (section 4). Its contents are
not part of the tree. No rule in this document but rule 1 of section 5 applies to them,
except where a reference in the tree brings one in.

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

### 3.5 A Flag node

| Field | Value |
|---|---|
| `type` | a type (section 3.6) |
| `values` | the values of an `enum` (section 3.6) |
| `required` | `true` or `false`; `false` when left out |
| `repeatable` | `true` or `false`; `false` when left out |
| `description` | a string |

A Flag whose node has no `type` is given without a value, as `--urgent`. A Flag whose node has
a `type` is given with a value, as `--state=unread`. No Flag node gives a Flag both forms.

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

A node has `values` when its `type` is `enum`, and only then. `values` is a JSON array of one
or more strings, no two of them the same. None of them holds an unpaired surrogate, which a
JSON string can hold but which has no UTF-8 encoding. A value matches when its octets equal
the UTF-8 encoding of one of them, with no normalisation.

A Segment is never empty and never starts with `-` (Specification, section 3.1), so as the
type of an Id node, an integer type matches no negative number and an `enum` matches no such
string.

### 3.7 Names and Labels

- An Action, a Flag name and a Label each match `name` in the Specification's grammar: a
  lowercase letter, then lowercase letters, digits and `-`.
- A Collection name is any string that is not empty, does not start with `-` and holds no
  unpaired surrogate (section 3.6). It is compared with a Segment octet for octet, in its
  UTF-8 encoding, with no normalisation.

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

A reference cannot stand for the root, for a map, or for anything that is not a node.

A document that a reference identifies need not be a Schema. Only the referenced values, and
what they contain, become part of the resolved tree.

## 5. Conformance

A Schema conforms when all of these hold:

1. It is a JSON text encoded in UTF-8, and so is every document a reference in its tree
   identifies. In none of them does an object have two fields with the same name.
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
     section 3.6 states.
6. The resolved tree is finite: no reference is reached again from inside its own referenced
   value. This limits only the tree. Values under `definitions` that the tree does not use
   can refer to each other in a cycle.

A reference can point outside the Schema's own document, so whether a Schema conforms depends
on the documents its references identify as they are when the references are resolved. A
Schema whose references all point into its own document depends on nothing else.

## 6. What a Schema describes

A conforming Schema describes a conforming command line exactly when the procedure below, run
on the Parse of that command line (Specification, section 3.3), does not fail. A Schema that
does not conform describes nothing, and a command line that does not conform is described by
no Schema.

The procedure walks the resolved tree. Where a step looks in a node's `actions`,
`collections` or `flags` and the node has no such field, it finds nothing there.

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
4. For each Flag name in the Parse, fail unless that Action node's `flags` has it. Then:
   - fail if the name has more than one occurrence and the Flag node's `repeatable` is not
     `true`;
   - where the Flag node has no `type`, fail if any occurrence has a value;
   - where the Flag node has a `type`, fail if any occurrence has no value, or has a value
     that does not match the type.
5. Fail if the Action node's `flags` has a Flag node whose `required` is `true` and whose
   Flag name is not in the Parse.

The Schema describes everything it lists and nothing else: a Collection, an Action or a Flag
the Schema does not list is not described, whatever the CLI itself accepts.

Step 2 is also what the Schema says each Segment of a described command line is: a
Collection, or an Id with its Label, and never both. A `description` takes no part in the
procedure, so two conforming Schemas that differ only in their `description` fields describe
the same command lines.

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
            "limit": { "type": "int32" },
            "format": { "type": "enum", "values": ["json", "yaml"] }
          }
        }
      },
      "member": {
        "id": { "label": "message-id", "type": "string" },
        "actions": { "show": {} }
      }
    }
  }
}
```

Described:

| Command line | What the Segments are |
|---|---|
| `help` | (empty Path) |
| `inbox help` | Collection |
| `inbox bob message list --state=unread --format=json` | Collection, Id `owner`, Collection |
| `inbox bob message 3f2a show` | Collection, Id `owner`, Collection, Id `message-id` |
| `outbox alice message create --to=bob --to=carol --subject=hi --urgent` | Collection, Id `sender`, Collection |

Not described:

| Command line | Why |
|---|---|
| `inbox bob help` | the Member node of `inbox` lists no Action `help` |
| `inbox bob message list --state=archived` | `archived` is not one of the `values` of `state` |
| `outbox alice message create --to=bob --urgent=yes` | `urgent` has no `type`, so it takes no value |
| `inbox bob message list --format=xml` | `xml` is not one of the `values` of `format` |
| `inbox bob message 3f2a show --format=json` | `show` lists no Flag `format` |
| `inbox bob message list --limit` | `limit` has a `type`, so it takes a value |
| `inbox bob message list --limit=007` | `007` is not the spelling of an integer |
| `inbox bob message list --verbose` | `list` lists no Flag `verbose` |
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

### 8.2 A Schema is not checked against its CLI

Whether a Schema conforms depends on its own document and the documents its references
identify (section 5), and not on the CLI. Nothing in them shows whether the CLI reads a
command line the way the Schema does. What a Schema says a Segment is holds only
where the CLI reads that Segment the same way, as section 6.3 of the Specification says of
the CLI's other duties.
