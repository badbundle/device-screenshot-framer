# Guidelines for agents

## Where documentation goes

The CLI's own help is the reference. `README.md` is only an introduction: what the tool does, how to install it, one or two examples, and which help command to run for the rest. Do not add option tables, config keys, device lists or other reference material to it.

| What | Where |
|---|---|
| Commands and options | The command's `abstract`, `discussion` and each option's `help`, in `Sources/framer/Commands/` |
| Config keys, defaults and layout recipes | The key's topic in `Sources/framer/Commands/ConfigCommand.swift` (`framer help config <key>`) |
| Devices, sizes and colours | `DeviceCatalog`, printed by `framer list-devices` |
| `FramerCore` API | Doc comments on the public types |
| Example images and how to make them | `docs/examples/README.md` |

- The help is the spec. Do not change the behaviour, name or default of anything it describes without updating it in the same change.
- Document a new option, config key or public type in the place above. A test fails if a config key is missing from its help topic, but nothing checks the wording or the defaults.
- Keep help short: what it does, the values it takes, the default. Lines in `ConfigCommand.swift` stay under 80 columns.
- Change the README only when the introduction itself is wrong, or for a major new capability, and then in a line or two.
- Prefer extending the existing shape (same naming conventions, same defaults, same error/warning behaviour) over introducing a parallel way of doing something.
- If a request conflicts with the help, say so before changing either.

## Comments

Do not over-comment. Code should be self-documenting through structure and naming.

- Choose names that make the intent clear; split functions rather than annotating long ones.
- No comments that restate what the code does, mark sections, or narrate steps.
- A comment is warranted only for a non-obvious *why*: a CoreGraphics coordinate quirk, an upstream frameit-frames irregularity, a deliberate trade-off. Keep it to a line or two.
