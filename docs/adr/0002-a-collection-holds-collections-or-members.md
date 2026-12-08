---
status: accepted
---

# In a Schema, a Collection holds Collections or Members, never both

A Schema says of each Segment in a described command line whether it is a Collection or an
Id, so that a Policy can be written against "the Member of `user`" and not against a token
position. That has to come from the Schema alone, and be the same for every reader: a Segment
with two possible readings is one a Caller can pick the convenient reading of. So in the
Schema format a Collection node has nested Collections or a Member node, and a Schema that
gives one both does not conform. After `user`, the next Segment is then always a Collection
name or always an Id.

This is stricter than the Specification, which only says a CLI SHOULD accept either
Collections or Ids at one position (section 4).

## Considered options

- **Allow both, and a Collection name wins.** `user admin show` would always be the Collection
  `admin`. A Schema could then describe both readings a CLI has at one position. Rejected
  because the CLI would have to read the Segment the same way for the Schema to be right, a
  Member whose Id equals a Collection name would be unreachable, and the simpler reading is at
  hand: `admin` is an Id of a `user` like any other.
- **Allow both, and accept either reading.** Describes the most command lines. Rejected
  because what the Segment is would then be ambiguous, which is the gap ADR 0001 closes for
  the Parse.

## Consequences

- For a conforming CLI that accepts both a Collection and an Id at one position, no
  conforming Schema describes both readings. Its Schema reads that position one way, and the
  command lines that need the other reading are not described.
- The rule holds for the root, which is a Collection node: the first Segment of every Path a
  Schema describes is a Collection name, or the first Segment of every one is an Id.
- All Members of a Collection are described alike. Something offered for one Member only,
  such as the administrators among users, is its own Collection or its own Action.
- Loosening this later would bring the ambiguity back, so it would need one of the rejected
  options' rules with it.
