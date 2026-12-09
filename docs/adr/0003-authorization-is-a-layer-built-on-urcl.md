---
status: accepted
---

# Authorization is a layer built on URCL, and a CLI gateway is a CLI

The Specification gave deciding who may run a command line as its motive, and placed duties
on a CLI gateway that existed only for a Decision: attribute a Principal, make the Request
available, run the CLI in an environment the Caller did not choose, pass the tokens
unchanged, refuse what does not conform. But a CLI gateway can stand in front of a CLI for
other reasons, and what URCL itself gives is narrower: a program that knows only the
Specification can say which Resource a command line names and which Action it takes. So the
Specification defines only that, and authorization is a layer built on it, as OAuth and
OpenID Connect are built on HTTP and HTTP keeps authentication schemes out of its core. The
layer is to be defined in a document of its own (urcl-qf7).

A CLI gateway is then another CLI in front of a CLI, as an HTTP gateway is another server in
front of a server. It may change the tokens, the output and the exit status. All of the
Specification's duties for a CLI bind it for the Resources it gives access to, whether it
meets them itself or relies on the CLI behind it.

## Considered options

- **Keep the CLI gateway's duties in the Specification.** Rejected because they bind every
  CLI gateway to authorization, and a CLI gateway that only adapts a CLI could not conform.
- **Bind a CLI gateway to pass the tokens unchanged.** Rejected because a CLI gateway in
  front of a CLI that does not conform has to rewrite them, and building such a CLI gateway
  is legitimate.

## Consequences

- The Specification has one kind of conforming program, the CLI. Its section on the CLI
  gateway says only that one is a CLI.
- A conforming CLI gateway in front of a CLI that does not conform meets the CLI's duties
  itself, for the Resources it gives access to.
- A CLI gateway may accept command lines that do not conform, such as `--help`, like any
  CLI. This amends ADR 0001, whose reasoning assumed a CLI gateway refuses them.
- Any CLI may refuse a command line, so refusing by a Schema needs no rule of its own.
- Until the authorization layer is written, the duties of a CLI gateway that makes Decisions
  are written nowhere; they stay in git history. Accepted because URCL has no downstreams
  (urcl-ler).
- The glossary keeps Principal, Request, Decision and Policy until the layer's document takes
  them, because this ADR uses Principal, Request and Decision, the glossary's entry for CLI
  gateway uses Decision, and ADR 0002 and the glossary's entry for URCL use Policy.
