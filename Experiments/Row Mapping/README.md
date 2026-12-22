# Row mapping: an experiment

A value (`Census.Check`) and its row (`Census.Check.Record`, table `checks`) stay two types, with one declared two-way mapping between them. Five forms of the same mapping stand side by side. Nothing here is meant for `main`.

| Target | Form |
|---|---|
| `Hand` | 0. Two conversions by hand, as census has today |
| `Pairs` | 1. `var body` over `Coding`, built from the coder package's own pairs, with a partial row as the buffer |
| `Coded` | 1. `var body` over `Coding`, holding one `SQL.Mapping`, with `Record?` as the buffer |
| `Fields` | 2. `body` as a field builder over `Optic.Isomorphism.Partial` |
| `Derived` | 3. `@Mapped` writes the body of form 2; `@Convert` names the one field that differs |

The shared tool is `SQL Mapping` with `SQL Mapping Macros`; `Pairs` alone needs `SQL Coding`. `Checks` holds the value and depends on `time` only.

## Results

| Form | Forgotten field, required | Forgotten field, with a default | Two fields swapped | Lines per table | Write, read per row |
|---|---|---|---|---|---|
| `Hand` | error | not caught | harmless: uses names | 46 | 0.24, 0.52 µs |
| `Pairs` | error | not caught | not caught | 88 | 6.2, 2.8 µs |
| `Coded` | error | error | not caught | 56 | 6.5, 6.3 µs |
| `Fields` | error | error | not caught | 32 | 5.6, 6.4 µs; 1.8, 2.5 µs with the body held |
| `Derived` | error | error | error | 21 | 5.9, 6.4 µs; 1.8, 2.5 µs with the body held |

A swap of `detail` and `run` in `Fields` puts each in the other's column, and the round trip still gives the same value. Only a check on the columns by name shows it.

Lines are the non-blank lines of `Census.Check.Record.swift`. Times are the `Bench` executables in release on 4 Linux cores: the median of 11 passes over 100,000 rows, and of that the middle of three runs. The forgotten-field cases are copies of the sources with a field `note` added, compiled with swiftc 6.4.4 and the settings of the manifest.

## What did not compile

`struct Fields<each Column, each Property> {}`

    error: generic type cannot declare more than one type pack

So the two packs stand on the initializer of `SQL.Mapping`, and its closures hold them.

`SQL.Group { SQL.Cell(\.detail) }.map(to: { $0 }, from: { $0 })` in a `body` over `Coding`

    error: cannot infer key path type from context; consider explicitly specifying a root type

With `\Record.detail` it compiles, and so does `map(to:from:)` over all eight members.

`@Mapped` that writes the public conformance itself, under `InternalImportsByDefault` with warnings as errors: `import SQL_Mapping` gives

    error: cannot use protocol 'Mapped' in a public or '@usableFromInline' conformance; 'SQL_Mapping' was not imported publicly

and `public import SQL_Mapping` gives

    error: public import of 'SQL_Mapping' was not used in public declarations or inlinable code

So the record names the conformance `SQL.Mapped` itself, as it does `SQL.Table`.
