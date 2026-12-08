# URCL Schema format

Status: draft. No tool has been built against this format yet.

## 1. Introduction

A Schema describes the command lines one CLI accepts. The Specification
([`SPEC.md`](SPEC.md)) gives every conforming command line one Parse without any knowledge of
the CLI; a Schema adds that knowledge. It says which Collections, Actions and Flags the CLI
has, and so which Segments of a Path are Collections and which are Ids.

This document defines three things:

- what a Schema document is (sections 2 to 4);
- when a Schema conforms (section 5);
- which command lines a conforming Schema describes, and how it labels their Segments
  (section 6).

It binds no program. Like a command line, a Schema conforms or it does not. Who writes a
Schema, how a program obtains one, and when a program reads or checks one are outside this
document. What a CLI gateway may do with a Schema is in section 5 of the Specification.

A Schema describes the command line only. It does not describe standard input, what an Action
prints, or an exit status (urcl-ezr). It does not say what an Action does: no Action is marked
as leaving Resources unchanged, and none is built in, `help` and `version` included.

Capitalised terms are defined in [`GLOSSARY.md`](GLOSSARY.md). In this document a field is one
name and value pair of a JSON object.

## 2. The document

A Schema is a JSON text (RFC 8259) encoded in UTF-8. A Schema can be written in another
notation, such as YAML, and converted; this document defines only the JSON form.

The Schema is a tree of nodes, each a JSON object. There are six kinds of node: the root, a
Collection, a Member, an Id, an Action and a Flag. Section 3 gives the fields each kind can
have. A node has no field that says which kind it is: its position in the tree decides.

## 3. The tree

In the tables below, a map is a JSON object whose field names are chosen by the Schema's
author and whose values are nodes of one kind. A field marked required is present in every
node of that kind; any other field can be left out.

### 3.1 The root

The root stands for the CLI itself, the Resource an empty Path names.

| Field | Value | |
|---|---|---|
| `urcl-schema` | the string `"0.1"`, the version of this format | required |
| `cli` | a non-empty string, the CLI's name | required |
| `version` | a string, the CLI's own version, in whatever form the CLI uses | |
| `description` | a string | |
| `actions` | a map of Actions, by Action name | |
| `collections` | a map of Collections, by Collection name | |
| `definitions` | a JSON object | |

`definitions` is a place to keep values that references point to (section 4). Its contents are
not part of the tree, and no rule in this document applies to them, except where a reference
in the tree brings one in.

### 3.2 A Collection

| Field | Value |
|---|---|
| `description` | a string |
| `actions` | a map of Actions taken on the whole Collection, by Action name |
| `collections` | a map of the Collections directly inside this one, by Collection name |
| `member` | a Member |

A Collection has `collections` or `member` or neither, and never both. The Segment after a
Collection is therefore a Collection name or an Id, decided by the Schema alone
([ADR 0002](docs/adr/0002-a-collection-holds-collections-or-members.md)).

### 3.3 A Member and its Id

A Member node stands for every Member of its Collection alike. A Schema cannot describe one
Member differently from another.

| Field | Value | |
|---|---|---|
| `id` | an Id | required |
| `actions` | a map of Actions taken on one Member, by Action name | |
| `collections` | a map of the Collections inside a Member, by Collection name | |

An Id node describes the Segment that picks the Member out.

| Field | Value | |
|---|---|---|
| `name` | a string, a label for this Id such as `owner` | required |
| `type` | a type (section 3.6) | required |
| `values` | the values of an `enum` (section 3.6) | |
| `description` | a string | |

No Id has the same `name` as the Id of a Member it sits inside: along any one Path, each Id
name appears once. The same name can appear on different branches of the tree.

### 3.4 An Action

| Field | Value |
|---|---|
| `description` | a string |
| `flags` | a map of Flags, by Flag name |

### 3.5 A Flag

| Field | Value |
|---|---|
| `type` | a type (section 3.6) |
| `values` | the values of an `enum` (section 3.6) |
| `required` | `true` or `false`; `false` when left out |
| `repeatable` | `true` or `false`; `false` when left out |
| `description` | a string |

A Flag with no `type` is given without a value, as `--json`. A Flag with a `type` is given with
a value, as `--state=unread`. No Flag is described in both forms.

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

`values` is present when the type is `enum` and absent otherwise. It is a JSON array of one or
more strings, no two of them equal. A value matches when its octets equal the UTF-8 encoding
of one of them, with no normalisation.

A Segment is never empty and never starts with `-` (Specification, section 3.1), so as the
type of an Id, an integer type matches no negative number and an `enum` matches no such string.

### 3.7 Names

- An Action name, a Flag name and an Id's `name` each match `name` in the Specification's
  grammar: a lowercase letter, then lowercase letters, digits and `-`.
- A Collection name is any string that is not empty and does not start with `-`. It is
  compared with a Segment octet for octet, in its UTF-8 encoding, with no normalisation.

## 4. References

Wherever the tree expects a Collection, a Member, an Id, an Action or a Flag, a Schema can
give a reference to one instead. A reference is a JSON object with these fields:

| Field | Value | |
|---|---|---|
| `$ref` | a string, a URI reference (RFC 3986) | required |
| `description` | a string | |

`$ref` is resolved against the URI the document holding it was read from. It identifies a JSON
document: the same one, another file, or one at a URL. Its fragment, when it has one, is a JSON
Pointer (RFC 6901) to a value inside that document; with no fragment it identifies the whole
document.

```
{ "$ref": "#/definitions/message" }
{ "$ref": "./message.json" }
{ "$ref": "shared.json#/flags/state" }
{ "$ref": "https://example.com/urcl/message.json" }
```

A reference resolves when its URI identifies a JSON document and its pointer finds a value in
it. That value is the target. A target can be a reference, which is resolved in turn, against
the URI of the document that holds it. A reference that leads back to itself through
references alone does not resolve.

The resolved tree is the Schema's tree with every reference replaced by its target. Where the
reference has a `description`, it replaces the target's; a reference to a Member has none,
because a Member has none. A reference has no other field, so nothing else about a target can
be changed where it is used.

A reference cannot stand for the root, for a map, or for anything that is not a node.

A document that a reference identifies need not be a Schema. Only its targets, and what they
contain, become part of the resolved tree.

## 5. Conformance

A Schema conforms when all of these hold:

1. It is a JSON text encoded in UTF-8, and so is every document a reference in its tree
   identifies. In none of them does an object have two fields with the same name.
2. Every reference in its tree resolves, and so does every reference in a target (section 4).
3. In the resolved tree, every node has the fields section 3 requires of its kind, has no
   field section 3 does not list for its kind, and gives each field a value of the form
   section 3 states. The kind is the one its position expects, whether the node was written in
   place or came from a reference.
4. In the resolved tree, every name follows section 3.7, no Collection has both `collections`
   and `member` (section 3.2), and each Id name appears once along any one Path (section 3.3).
5. The resolved tree is finite: no reference is reached again, through `collections` or
   `member`, from inside its own target.

A reference can point outside the Schema's own document, so whether a Schema conforms depends
on the documents its references identify as they are when the references are resolved. A
Schema whose references all point into its own document depends on nothing else.

## 6. What a Schema describes

A Schema describes a command line, or does not. Only a conforming Schema describes anything,
and only a conforming command line is described.

Given the Parse of a conforming command line (Specification, section 3.3), this procedure
walks the resolved tree. It fails when the Schema does not describe the command line.

1. Start at the root.
2. Take the Segments of the Path in order. For each:
   - at the root or at a Member, fail unless the node's `collections` has a Collection whose
     name equals the Segment; move to it, and label the Segment a Collection;
   - at a Collection that has `collections`, do the same;
   - at a Collection that has a `member`, fail unless the Segment matches the type of the
     Member's Id; move to the Member, and label the Segment an Id, under that Id's `name`;
   - at a Collection that has neither, fail.
3. Fail unless the `actions` of the node reached has the Action of the Parse.
4. For each Flag name in the Parse, fail unless that Action's `flags` has it. Then:
   - fail if the name has more than one occurrence and the Flag's `repeatable` is not `true`;
   - where the Flag has no `type`, fail if any occurrence has a value;
   - where the Flag has a `type`, fail if any occurrence has no value, or has a value that
     does not match the type.
5. Fail if the Action's `flags` has a Flag whose `required` is `true` and whose name is not
   in the Parse.

A node that lacks `actions`, `collections` or `flags` is treated as having an empty one.

The Schema describes everything it lists and nothing else: a Collection, an Action or a Flag
the Schema does not list is not described, whatever the CLI itself accepts.

The labels from step 2 are part of what the Schema says about a described command line: each
Segment is a Collection or an Id, and never both. A `description` takes no part in the
procedure, so changing one never changes which command lines a Schema describes.

## 7. Example

```json
{
  "urcl-schema": "0.1",
  "cli": "snailbox",
  "description": "Mail between agents.",
  "actions": { "help": {}, "version": {} },
  "collections": {
    "inbox": {
      "actions": { "help": {} },
      "member": {
        "id": { "name": "owner", "type": "string", "description": "Whose inbox." },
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
        "id": { "name": "sender", "type": "string" },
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
                  "subject": { "type": "string" }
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
            "json": {}
          }
        }
      },
      "member": {
        "id": { "name": "message-id", "type": "string" },
        "actions": { "show": {} }
      }
    }
  }
}
```

Described:

| Command line | Labels of the Segments |
|---|---|
| `help` | (empty Path) |
| `inbox help` | Collection |
| `inbox bob message list --state=unread --json` | Collection, Id `owner`, Collection |
| `inbox bob message 3f2a show` | Collection, Id `owner`, Collection, Id `message-id` |
| `outbox alice message create --to=bob --to=carol --subject=hi` | Collection, Id `sender`, Collection |

Not described:

| Command line | Why |
|---|---|
| `inbox bob help` | the Member of `inbox` lists no Action `help` |
| `inbox bob message list --state=archived` | `archived` is not one of the `values` of `state` |
| `inbox bob message list --json=true` | `json` has no `type`, so it takes no value |
| `inbox bob message list --limit` | `limit` has a `type`, so it takes a value |
| `inbox bob message list --limit=007` | `007` is not the spelling of an integer |
| `inbox bob message list --verbose` | `list` lists no Flag `verbose` |
| `outbox alice message create --subject=hi` | `to` is required |
| `outbox alice message create --to=bob --subject=a --subject=b` | `subject` is not repeatable |
| `cloud aws sqs MyQueue describe` | the root lists no Collection `cloud` |
| `--help` | the command line does not conform |

## 8. Security considerations

This section gives advice and adds no rule.

A reference can name a file or a URL (section 4). Whatever program resolves it reads that
file or fetches that URL with its own rights, which the author of the Schema may lack: a
Schema can point a reference at a file only the program can read, or at an address only the
program can reach. And whoever controls a document that a Schema refers to controls that part
of the Schema.

A program avoids both by resolving a Schema's references ahead of time, from locations its
operator chose, and not while it handles command lines: for a CLI gateway, when it is built
or configured.
