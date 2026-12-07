---
status: accepted
---

# A command line has one parse, found from its tokens alone

A CLI gateway has to say which Path and Action a command line has before anything can be
decided, and it must reach the same reading the CLI does: any gap between the two is where a
Caller gets a refused command line through. So the grammar is built so that a conforming
command line has exactly one Parse, found with no knowledge of the CLI, and a Schema takes
no part in parsing. A conforming CLI gateway that holds a Schema refuses more command lines
and reads none differently.

## Considered options

- **A Schema each CLI publishes, used to parse.** It would allow friendlier forms: a default
  Action, value-less Flags told apart from valued ones by declaration. Rejected because a
  CLI gateway with the Schema and one without, or with a stale one, would read the same
  tokens differently.
- **Two flavours, a Schema-free one and a stricter Schema-aware one.** Kept, in the only
  form that cannot disagree: the Schema-aware flavour is the Schema-free parse plus extra
  refusals.
- **Flags as `--name value`, two tokens.** The familiar form. Rejected because without a
  Schema `--json --limit 5` has two readings. Requiring every Flag to take a value would
  remove the ambiguity at the cost of `--json true`, and a dropped token would still shift
  every pair after it. `--name` or `--name=value` makes each token parse without looking at
  its neighbours.
- **Collections and Ids alternating, told apart by position.** The Parse would then label
  each Segment. Rejected because the single Parse does not depend on it, and it forbids two
  Collections in a row: `aws sqs MyQueue describe` would be refused for putting `MyQueue`
  where a Collection is expected. Which Segment is which stays the CLI's knowledge.

## Consequences

- A Segment cannot start with `-`, and nothing positional can follow a Flag.
- A command line cut short can still conform: `inbox` alone is the Action `inbox` on the
  empty Path. The CLI, not the CLI gateway, is what reports that Action as unknown.
- Forms such as `--help` do not conform. A CLI may keep them for people typing directly; a
  conforming CLI gateway refuses them, so a CLI that wants help available through one offers
  it as an Action.
