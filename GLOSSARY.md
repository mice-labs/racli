# RACLI

A convention for the shape of a command line, so that a tool outside the CLI can decide who
may run which command without knowing that CLI.

## Language

**RACLI**:
Resource-Action Command Line Interface: a convention for how a command line names a Resource
and the Action taken on it. It is not a program, and it is not a policy format.
_Avoid_: RACL, Restline, standard

**Specification**:
The document that defines RACLI, `SPEC.md`.
_Avoid_: standard, RFC

**Resource**:
What a Path names and an Action is taken on: a whole Collection, one member of it or, for an
empty Path, the CLI itself.
_Avoid_: object, entity, target

**Collection**:
A named set of Resources of one kind, written in the singular, such as `inbox` or `message`.
A Collection can sit inside a member of another Collection.
_Avoid_: noun, resource type, group, subcommand

**Id**:
The token that picks one member out of a Collection, such as `bob` in `inbox bob`.
_Avoid_: name, key, slug

**Path**:
The part of a command line that names the Resource acted on: Collections alternating with
Ids, starting with a Collection. A Path ending in a Collection names that whole Collection,
one ending in an Id names a single member of it, and an empty Path names the CLI itself.
_Avoid_: route, URL, resource name, arguments

**Action**:
The word in a command line that says what is done to the Resource it names, such as `list`,
`show` or `reply`. RACLI gives no Action a meaning: each CLI chooses its own, and none is
assumed safe.
_Avoid_: verb, method, operation, subcommand

**Flag**:
A single token after the Action, `--name` or `--name=value`, that carries what a command
line says beyond its Resource and Action. A name given more than once holds a list.
_Avoid_: option, switch, argument, parameter

**CLI gateway**:
A program that stands between a caller and a conforming CLI: it parses the command line,
asks for a decision, and either runs the command unchanged or refuses it. It is the Policy
Enforcement Point of authorization standards; whatever decides is the Policy Decision Point.
_Avoid_: gateway (alone), API gateway, middleware, interpreter, enforcer, wrapper, shim, proxy

**Principal**:
The verified identity a CLI gateway attributes a command to. It never comes from the command
line.
_Avoid_: user, agent, identity

**Schema**:
A description of one conforming CLI: its Collections, the Actions each allows and the Flags
each Action takes. A command line has the same meaning with or without one; a Schema only
gives grounds to refuse a command it does not describe.
_Avoid_: spec, manifest, grammar (for a Schema)
