# sql

Use this package to build SQL statements from Swift types and to decode result rows back into them, when the database and driver are supplied by another package. Start from `SQL.Table`, declared with the `@Table` macro from the SQL Macros product, and from `SQL.Migrator` for migrations. If you want a ready SQLite store, use sqlite. If you want PostgreSQL, use postgresql. If you need the dialect and connection types a statement is rendered and run with, use iso-9075.

## Laws

- A statement is a fragment, not a string. A dialect from iso-9075 turns it into SQL with one placeholder per value, in order, and returns the values beside it. The package ships no dialect or driver, except `SQL.Recording`, which records what it is given; after `fail(_:)` its next scope fails with that error before its body runs.
- The SQL Test `.sql` snapshot strategy shows values inline. It is not what a dialect sends.
- The SQL Test `.rows` strategy draws the rows a statement returns as a table: one column per tuple element; a cell, or a property a cell shows, is what its `drawing` closure returns where that is not `nil`; otherwise `nil` for an absent value, a quoted literal for a string, a type's own description where it has one, the SQL literal it binds as where it has none, and otherwise its type name with one line per stored property. No rows draw as `(No results)`, and a thrown error as its description.
- Comparing with `==` or `!=` on an expression does not compile. `eq` and `neq` compare with `=` and `<>`, so a null on either side never matches. `is` and `isNot` compare null-safely.
- In an update, a plain Swift value assigned to a column does not compile. Wrap it in `#bind`.
- A stored property whose type cannot be a column is a compile error in `@Table`. Give it `@Column(as:)` or `@Ephemeral`. An enum table's associated value must not be optional.
- Clauses of the same kind combine with AND, each in parentheses. Adding two `SQL.Where` values drops duplicate predicates.
- A statement with nothing to do renders as an empty fragment, not as an error: `SQL.Table.none`, an insert with no rows, an update with no assignments. Skip it before executing.
- An insert with an update filter but no `DO UPDATE` assignments traps at render time.
- A draft with an absent primary key renders `DEFAULT`, or whatever the dialect spells as its default key. An offset without a limit renders the dialect's unbounded limit, `LIMIT ALL` by default.
- An enum table binds the active case and NULL for the others. It decodes the case whose column is set.
- A `UInt64` above `Int64.max` binds as an invalid value that carries a failure. It is never truncated.
- `Time.Instant.Offset<Epoch, Unit>` stores an instant as an integer, the count of `Unit` since `Epoch`. `Time.Instant.Offset<Time.Epoch.Unix, Time.Second>` is the whole seconds since the Unix epoch. Use it with `@Column(as:)` for a `BIGINT` column that holds a time. A count that is not an instant throws `SQL.Query.Decoding.Error.dataCorrupted`, and a missing value throws `.missingRequiredColumn`.
- `Time.Instant.Text` stores an instant as the text a timestamp binding writes. Text that is not a timestamp throws `SQL.Query.Decoding.Error.dataCorrupted`, and a missing value throws `.missingRequiredColumn`.
- A statement runs on a connection that its scope lent: `execute(_:)` and the `fetch` family borrow the connection and work on one that is neither copyable nor escapable. A `SQL.Migration` borrows its connection too, so a migration cannot keep it.
- `SQL.Migrator` runs pending migrations in registration order and tracks them by name in the `_sql_migrations` table. Each runs in one write together with its record. A failing migration throws `SQL.Migrator.Error.migration(name:_:)`, is not recorded, and leaves the earlier ones applied. A migration registered under a new name runs even when later ones have already been applied.
- `migrate(_:before:)` runs, in order, the pending migrations registered before the one it names, for a test of that migration. A name not registered throws `missing(name:)` before the database is touched.
- A `SQL.Transaction` is a value whose `run` executes on a lent connection and throws its own typed error. `read(_:)` and `write(_:)` of one whose error is a `SQL.Failure` give back the body's error for a database failure too: the error made from the `ISO.9075.Error`. `ISO.9075.Error` is itself a `SQL.Failure`. A write whose transaction throws rolls back everything it ran.
- `read(lifting:_:)` and `write(lifting:_:)` do the same for a closure: the body throws a `SQL.Failure`, and a database failure arrives as that type.
- `SQL.Migrator.migrateAll(_:on:)` runs several migrators in the order given, each with its own table, for a database of several schemas; the first that fails stops the rest. `migrateAll(_:in:)` runs them on one lent connection, inside the caller's transaction.
- `SQL.Batch.forEach(_:chunkSize:_:)` hands the body the items in order, in slices of at most `chunkSize` (500 unless stated, below the bind-parameter limits of SQLite and PostgreSQL), for an insert of many rows. No items means no call.
- `reachable` is true exactly when an empty read succeeds. It has no deadline of its own: a caller that needs an answer in time gives it one.
- `contains(literal:)` matches text that holds the literal as written: `%`, `_` and `\` in it are escaped and match only themselves.
- `SQL.Table.insertion(_:)` is the insert of one row.
- SQL Revision: a `SQL.Revision` is a table of one row holding a number. `write(_:moving:)` moves it on by one inside the write and `write(_:holding:)` takes its row lock without moving it, so writers queue on the row; a write that fails leaves it where it was. `SQL.Revision.Read` gives a value with the revision it was read at, in one read.
- `SQL.Revision.Memo` answers a key at the revision now from what it kept at that revision, and reads the value again once the revision has moved. A value is kept at the revision it was read at, never over a newer one. A read costs one transaction for the revision and, unless kept, one for the value. With a `SQL.Revision.Pin`, every read of one pass is answered at the revision the pass read first. Memo and pin each hold their state under one `Lock`: requests that run at once share them, and no look-up or keep suspends inside.
- SQL Test Support's `Laws.violations(of:)` checks statements, rollbacks, transactions, `contains(literal:)`, reachability and the revision on any engine. `Laws.Collector` gathers the laws a run finds broken (`expect`, `attempt`, `record`) instead of stopping at the first; `Laws.absent` and `Laws.refusal` say whether and how a body refused.
- `SQL.Counting` runs every transaction on its base and counts reads, writes and rollbacks, one each.
- `Laws.lock(of:)` writes one line per migration, in the order they run: `SQL.Migration.lock(_:)`: its name and the SHA-256 of the statements it renders on a recording `SQL.Recording`, each statement's SQL and values. `Laws.violations(of:locked:)` reports a locked migration that renders other statements, one that runs and is not locked, and one locked that no longer runs. A migration that reads rows sees none there.
- `Laws.violations(of:snapshot:ignoring:)` compares a migrated database's `ISO.9075.Schema`, as it prints, with a committed snapshot. Run on each engine against one snapshot, it also says the engines agree. `Laws.describing` and `Laws.described` are the tables and the schema every driver must read alike.

## Notice

This repository is a fork of [pointfreeco/swift-structured-queries](https://github.com/pointfreeco/swift-structured-queries).

That work is under the MIT License:

```
MIT License

Copyright (c) 2025 Point-Free, Inc.

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
