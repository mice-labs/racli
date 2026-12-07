# RACLI

A convention for the shape of a command line, so that a tool outside the CLI can decide who
may run which command line without knowing that CLI.

## Language

**RACLI**:
Resource-Action Command Line Interface: a convention for how a command line names a Resource
and the Action taken on it. It is not a program, and it is not a policy format.
_Avoid_: RACL, Restline, standard

**Specification**:
The document that defines RACLI, `SPEC.md`.
_Avoid_: standard, RFC

**Conforming**:
Of a command line: having a parse under the Specification. Of a CLI or a CLI gateway:
meeting every requirement the Specification places on it.
_Avoid_: compliant, valid, RACLI-shaped

### The command line

**Command line**:
The tokens given to a CLI, not counting the one that names the program.
_Avoid_: command, argv, arguments, invocation

**Resource**:
A thing a CLI holds that an Action can be taken on: a whole Collection, one member of a
Collection, or the CLI itself.
_Avoid_: object, entity, target

**Collection**:
A named set of Resources of one kind, such as `inbox` or `message`. A Collection can sit
inside a member of another Collection.
_Avoid_: noun, resource type, group, subcommand

**Id**:
A token that picks one member out of a Collection, such as `bob` in `inbox bob`.
_Avoid_: name, key, slug

**Path**:
The part of a command line that names a Resource: Collections alternating with Ids, starting
with a Collection.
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
A program that stands between a Caller and a CLI and decides whether each command line is
run. Authorization standards call this role a Policy Enforcement Point.
_Avoid_: gateway (alone), API gateway, middleware, interpreter, enforcer, wrapper, shim, proxy

**Principal**:
The verified identity a CLI gateway attributes a command line to, taken from something the
Caller cannot choose.
_Avoid_: user, agent, identity

**Request**:
What a decision about a command line is made from: the Principal, which CLI it is for, and
its Path, Action and Flags.
_Avoid_: query, call, context

**Schema**:
A description of the command lines one CLI accepts, which a CLI gateway can hold to refuse
the rest.
_Avoid_: manifest, grammar
