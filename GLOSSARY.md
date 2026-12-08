# URCL

A convention for the shape of a command line, so that a tool outside the CLI can decide who
may run which command line without knowing that CLI.

## Language

**URCL**:
Uniform Resource Command Line: an open convention for how a command line names a Resource
and the Action taken on it. It is not a program, and it is not a form for a Policy.
_Avoid_: RACLI, RACL, OCLI, Open CLI, Restline, standard, protocol

**Specification**:
The document that defines URCL, `SPEC.md`.
_Avoid_: standard, RFC

**Conforming**:
Of a command line: matching the Specification's grammar. Of a CLI or a CLI gateway: meeting
every MUST the Specification places on it. Of a Schema: meeting every rule of the Schema
format.
_Avoid_: compliant, valid, URCL-shaped

### The command line

**Command line**:
The tokens given to a CLI, not counting the one that names the program.
_Avoid_: command, argv, arguments, invocation

**Parse**:
What a conforming command line breaks down into: its Path, its Action and its Flags.
_Avoid_: AST, parse result, parsed command

**Resource**:
A thing a CLI holds that an Action can be taken on: a whole Collection, one Member of a
Collection, or the CLI itself.
_Avoid_: object, entity, target

**Collection**:
A named set of Resources of one kind, such as `inbox` or `message`. A Collection can sit
inside a Member of another Collection, or inside another Collection. The CLI itself is the
outermost Collection, which no Segment names.
_Avoid_: noun, resource type, group, subcommand

**Member**:
One Resource in a Collection, picked out by an Id.
_Avoid_: item, element, instance, entry

**Id**:
Text that picks one Member out of a Collection, such as `bob` in `inbox bob` or in
`--to=bob`.
_Avoid_: name, key, slug

**Segment**:
One token of a Path: a Collection or an Id.
_Avoid_: component, part, positional

**Path**:
The Segments of a command line, which together name a Resource.
_Avoid_: route, URL, resource name, arguments

**Action**:
The word in a command line that says what is done to the Resource its Path names, such as
`list`, `show` or `reply`.
_Avoid_: verb, method, operation, subcommand

**Flag**:
A token after the Action that carries what a command line says beyond its Path and Action.
_Avoid_: option, switch, argument, parameter

### Deciding who may run one

**Caller**:
Whoever gives a command line to a CLI or to a CLI gateway.
_Avoid_: user, client, agent

**CLI gateway**:
A program that stands between a Caller and a CLI and runs or refuses each command line.
Authorization standards call this role a Policy Enforcement Point.
_Avoid_: gateway (alone), API gateway, middleware, interpreter, enforcer, wrapper, shim, proxy

**Principal**:
The verified identity a CLI gateway attributes a command line to.
_Avoid_: user, agent, identity

**Request**:
What a Decision about a command line is made from: the Principal, which CLI the command line
is for, and the Parse.
_Avoid_: query, call, context

**Decision**:
The answer, run or refuse, that a CLI gateway acts on for one Request.
_Avoid_: verdict, authorization, result

**Policy**:
The rules a Decision is made by. URCL defines no form for one.
_Avoid_: ACL, permissions, ruleset

**Schema**:
A description of command lines for one CLI, in the format `SCHEMA.md` defines. It describes a
command line only when it lists every Collection, Action and Flag the command line uses,
whatever the CLI itself accepts.
_Avoid_: manifest, grammar, API, interface

**Label**:
The word a Schema gives to the Ids at one position in a Path, such as `owner` for `bob` in
`inbox bob`.
_Avoid_: name, parameter, variable
