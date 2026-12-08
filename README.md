# URCL

Uniform Resource Command Line: an open, REST-inspired convention for CLIs.

A conforming command line is a Path that names a Resource, one Action, then Flags:

```
snailbox inbox bob message list --state=unread
snailbox inbox bob message 3f2a show
snailbox outbox alice message create --to=bob --subject=hi
```

Because every conforming command line has this shape, a program that knows nothing else
about a conforming CLI can still say which Resource a command line names and which Action it
takes, and so decide who may run it. That program, a CLI gateway, is not in this repo; this
repo holds only the convention.

- [`SPEC.md`](SPEC.md): the Specification.
- [`SCHEMA.md`](SCHEMA.md): the format of a Schema, which describes the command lines one CLI
  accepts.
- [`GLOSSARY.md`](GLOSSARY.md): the terms both use.
- [`docs/adr/`](docs/adr/): why it is the way it is.

Anyone may implement the convention. This repo is licensed under
[Apache-2.0](LICENSE).
