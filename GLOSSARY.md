# URCL

A convention that gives a command line one shape, so that a program that knows only the
Specification can say which Resource a command line names and which Action it takes,
whatever the CLI. Deciding who may run a command line is one thing this makes possible, and
is for a layer built on URCL to define, not the Specification.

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

**CLI**:
A program that is given a command line and runs it or refuses it.
_Avoid_: tool, command, binary, app

**Refuse**:
Of a CLI or a CLI gateway: to decline a command line without changing any Resource.
_Avoid_: reject, deny, block, fail

**Command line**:
The tokens given to a CLI, not counting the one that names the program.
_Avoid_: command, argv, arguments, invocation

**Parse**:
What a conforming command line breaks down into: its Path, its Action and its Flags.
_Avoid_: AST, parse result, parsed command

**Resource**:
A thing an Action can be taken on: a whole Collection or one Member of a Collection.
_Avoid_: object, entity, target

**Collection**:
A set of Resources, such as `inbox` or `message`. A Segment names it, except for the
outermost Collection, which is the CLI itself. A Collection can sit inside a Member of
another Collection, or inside another Collection.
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

**Reserved Flag**:
A Flag whose name URCL gives one meaning for every CLI, such as `format`. A CLI need not
offer it.
_Avoid_: standard flag, standardized flag, common flag, global flag, header

**Format**:
A value of the `format` Flag, naming the representation of what a CLI writes to standard
output, such as `json`.
_Avoid_: media type, content type, encoding

### Deciding who may run one

**Caller**:
Whoever gives a command line to a CLI or to a CLI gateway.
_Avoid_: user, client, agent

**CLI gateway**:
A CLI that stands between a Caller and another CLI, and runs or refuses each command line
given for it. One that does so by a Decision is what authorization standards call a Policy
Enforcement Point.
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
A description of command lines for one CLI and of what their Actions print, in the format
`SCHEMA.md` defines.
_Avoid_: manifest, grammar, API, interface

**Label**:
The word a Schema gives to the Ids at one position in a Path, such as `owner` for `bob` in
`inbox bob`.
_Avoid_: name, parameter, variable

**Shape**:
A description of the document standard output holds for one exit status and one Format,
written as a JSON Schema.
_Avoid_: schema (alone), type, model
