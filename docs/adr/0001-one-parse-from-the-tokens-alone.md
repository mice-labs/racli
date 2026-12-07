---
status: accepted
---

# A command line has one parse, found from its tokens alone

A CLI gateway has to say which Resource and Action a command line names before it can decide
anything, and it must reach the same reading the CLI does: any gap between the two is where
a caller gets a refused command through. So the grammar is built to have at most one parse
that needs no knowledge of the CLI, and a Schema never takes part in parsing. A CLI gateway
holding a Schema refuses more command lines; it never reads one differently.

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
- **A fixed set of Actions with defined meanings** (`list` and `show` free of effects).
  Rejected for now: a policy that allows Actions by name never needed the meaning, and a
  Schema can carry it later.

## Consequences

- Ids cannot start with `-`, and nothing positional can follow a Flag.
- An incomplete command line still parses: `inbox` alone is the Action `inbox` on the empty
  Path. The CLI, not the parser, reports it as unknown.
- Forms such as `--help` do not conform. A CLI may keep them for people typing directly; a
  CLI gateway refuses them, so a CLI that wants help available through one offers it as an
  Action.
