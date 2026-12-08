---
status: accepted
---

# In a Schema, a Collection holds Collections or Members, never both

A Schema labels each Segment of a described command line as a Collection or an Id, so that a
Policy can be written against "the Member of `user`" and not against a token position. The
label has to come from the Schema alone, and be the same for every reader: a Segment with two
possible labels is one a Caller can pick the convenient reading of. So in the Schema format a
Collection has nested Collections or a Member, and a Schema that gives one both does not
conform. After `user`, the next Segment is then always a Collection name or always an Id.

This is stricter than the Specification, which only says a CLI SHOULD accept either
Collections or Ids at one position (section 4).

## Considered options

- **Allow both, and a Collection name wins.** `user admin show` would always be the Collection
  `admin`. Every conforming CLI could have a Schema. Rejected because the CLI would have to
  read the Segment the same way for the label to be true, a Member whose Id equals a
  Collection name would be unreachable, and the simpler reading is at hand: `admin` is an Id
  of a `user` like any other.
- **Allow both, and accept either reading.** Describes the most CLIs. Rejected because the
  label is then ambiguous, which is the gap ADR 0001 closes for the Parse.

## Consequences

- A conforming CLI that accepts both a Collection and an Id at one position cannot have a
  conforming Schema.
- All Members of a Collection are described alike. Something offered for one Member only,
  such as the administrators among users, is its own Collection or its own Action.
- Loosening this later would bring the ambiguity back, so it would need one of the rejected
  options' rules with it.
