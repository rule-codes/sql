# sql

Use this package to build SQL statements from Swift types and to decode result rows back into them, when the database and driver are supplied by another package.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/sql", branch: "main")`
- `.product(name: "SQL", package: "sql")`
- `.product(name: "SQL Macros", package: "sql")`
- `.product(name: "SQL Foundation Integration", package: "sql")`
- `.product(name: "SQL Migrations", package: "sql")`
- `.product(name: "SQL Revision", package: "sql")`
- `.product(name: "SQL Interface", package: "sql")`, which needs `traits: ["Interface"]` on the `.package` line
- `.product(name: "SQL Test Support", package: "sql")`
- `.product(name: "SQL Test", package: "sql")`, which needs `traits: ["Test"]` on the `.package` line

Module `Async` here has the same name as the one of vapor/core; to use both, write:

`.product(name: "Async", package: "core", moduleAliases: ["Async": "VaporAsync"])`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `SQL` (library)
- `SQL Macros` (library)
- `SQL Foundation Integration` (library)
- `SQL Migrations` (library)
- `SQL Revision` (library)
- `SQL Interface` (library)
- `SQL Test Support` (library)
- `SQL Test` (library)

## Traits

- `Tagged`
- `ISO_639`
- `IETF_RFC_3986`
- `IETF_RFC_9110`
- `Slug`
- `Decimal`
- `ISO_4217`
- `NIST_FIPS_180`
- `JSON`
- `Interface`
- `Test`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### SQL

- `Never.Definition` (struct)
- `Never.Definition.QueryValue` (typealias)
- `Never.QueryValue` (typealias)
- `Never.Selection` (struct)
- `Never.Selection.QueryValue` (typealias)
- `Optional.Definition` (struct)
- `Optional.Definition.Primary` (struct)
- `Optional.Definition.Primary.Root` (typealias)
- `Optional.Definition.Primary.Value` (typealias)
- `Optional.Definition.PrimaryKey` (typealias)
- `Optional.Definition.QueryValue` (typealias)
- `Optional.Draft` (typealias)
- `Optional.QueryOutput` (typealias)
- `Optional.QueryValue` (typealias)
- `Optional.QueryValue` (typealias)
- `Optional.Selection` (typealias)
- `Optional.SourceTable` (typealias)
- `RawRepresentable.RawRepresentation` (typealias)
- `SQL` (enum)
- `SQL.Alias` (protocol)
- `SQL.Aliased` (struct)
- `SQL.Aliased.Definition` (struct)
- `SQL.Aliased.Definition.PrimaryKey` (typealias)
- `SQL.Aliased.Definition.QueryValue` (typealias)
- `SQL.Aliased.Draft` (typealias)
- `SQL.Aliased.Primary` (struct)
- `SQL.Aliased.Primary.Root` (typealias)
- `SQL.Aliased.Primary.Value` (typealias)
- `SQL.Aliased.QueryOutput` (typealias)
- `SQL.Aliased.QueryValue` (typealias)
- `SQL.Aliased.Selection` (struct)
- `SQL.Aliased.Selection.QueryValue` (typealias)
- `SQL.Aliased.SourceTable` (typealias)
- `SQL.Awaited` (struct)
- `SQL.Awaited.Connection` (typealias)
- `SQL.Batch` (enum)
- `SQL.CTE` (struct)
- `SQL.CTE.Builder` (enum)
- `SQL.CTE.Materialization` (enum)
- `SQL.CTE.QueryValue` (typealias)
- `SQL.Case` (struct)
- `SQL.Cases` (struct)
- `SQL.Collation` (protocol)
- `SQL.Collations` (enum)
- `SQL.Collations.Bytes` (struct)
- `SQL.Collations.Named` (struct)
- `SQL.Column` (struct)
- `SQL.Columns` (enum)
- `SQL.Columns.Case` (struct)
- `SQL.Columns.Case.QueryValue` (typealias)
- `SQL.Columns.Case.Value` (typealias)
- `SQL.Columns.Expression` (protocol)
- `SQL.Columns.Generated` (struct)
- `SQL.Columns.Generated.QueryValue` (typealias)
- `SQL.Columns.Group` (struct)
- `SQL.Columns.Group.QueryValue` (typealias)
- `SQL.Columns.Group.Value` (typealias)
- `SQL.Columns.Nullable` (struct)
- `SQL.Columns.Nullable.QueryValue` (typealias)
- `SQL.Columns.Nullable.Value` (typealias)
- `SQL.Columns.Stored` (struct)
- `SQL.Columns.Stored.QueryValue` (typealias)
- `SQL.Columns.Values` (struct)
- `SQL.Columns.Values.QueryValue` (typealias)
- `SQL.Columns.Variant` (struct)
- `SQL.Columns.Variant.QueryValue` (typealias)
- `SQL.Columns.Variant.Value` (typealias)
- `SQL.Columns.Writable` (protocol)
- `SQL.Completion` (enum)
- `SQL.Compound` (struct)
- `SQL.Compound.From` (typealias)
- `SQL.Compound.Joins` (typealias)
- `SQL.Connection` (typealias)
- `SQL.Definition` (protocol)
- `SQL.Delete` (struct)
- `SQL.Delete.QueryValue` (typealias)
- `SQL.DeleteOf` (typealias)
- `SQL.Draft` (protocol)
- `SQL.Draft.PrimaryKey` (typealias)
- `SQL.Expression` (struct)
- `SQL.Expression.From` (typealias)
- `SQL.Failure` (protocol)
- `SQL.Fetching` (struct)
- `SQL.Follow` (enum)
- `SQL.Follow.Database` (protocol)
- `SQL.Follow.Read` (struct)
- `SQL.Follow.Read.Element` (typealias)
- `SQL.Follow.Read.Failure` (typealias)
- `SQL.Follow.Read.Iterator` (struct)
- `SQL.Follow.Read.Next` (typealias)
- `SQL.Held` (struct)
- `SQL.Insert` (struct)
- `SQL.Insert.From` (typealias)
- `SQL.Insert.QueryValue` (typealias)
- `SQL.InsertOf` (typealias)
- `SQL.Keyed` (enum)
- `SQL.Keyed.Definition` (protocol)
- `SQL.Keyed.Table` (protocol)
- `SQL.Layout` (struct)
- `SQL.Layout.Column` (struct)
- `SQL.Loaded` (struct)
- `SQL.Loading` (protocol)
- `SQL.Mapped` (protocol)
- `SQL.Mapped.Field` (typealias)
- `SQL.Mapping` (struct)
- `SQL.Mapping.Builder` (enum)
- `SQL.Mapping.Field` (struct)
- `SQL.Nulls` (enum)
- `SQL.Observation` (struct)
- `SQL.Observation.Bound` (struct)
- `SQL.Observation.Database` (protocol)
- `SQL.Observation.Observers` (class)
- `SQL.Observation.Observers.Waits` (struct)
- `SQL.Observation.Subscription` (class)
- `SQL.Observation.Wait` (struct)
- `SQL.Own` (struct)
- `SQL.Page` (struct)
- `SQL.Page.Coder` (struct)
- `SQL.Paged` (struct)
- `SQL.Primary` (struct)
- `SQL.Quantifier` (enum)
- `SQL.Query` (enum)
- `SQL.Query.Aggregate` (struct)
- `SQL.Query.Binary` (struct)
- `SQL.Query.Bindable` (protocol)
- `SQL.Query.Binding` (struct)
- `SQL.Query.Builder` (enum)
- `SQL.Query.Coalesce` (struct)
- `SQL.Query.Decodable` (protocol)
- `SQL.Query.Decoder` (protocol)
- `SQL.Query.Decoding` (enum)
- `SQL.Query.Decoding.Error` (enum)
- `SQL.Query.Decoding.Row` (struct)
- `SQL.Query.Expression` (protocol)
- `SQL.Query.Function` (struct)
- `SQL.Query.Partial` (protocol)
- `SQL.Query.Representable` (protocol)
- `SQL.Query.Select` (protocol)
- `SQL.Related` (struct)
- `SQL.Row` (struct)
- `SQL.Rows` (struct)
- `SQL.Rows.Builder` (enum)
- `SQL.Search` (enum)
- `SQL.Search.Answer` (enum)
- `SQL.Search.Column` (struct)
- `SQL.Search.Document` (struct)
- `SQL.Search.Engine` (struct)
- `SQL.Search.Engine.Indexing` (struct)
- `SQL.Search.Field` (enum)
- `SQL.Search.Hit` (struct)
- `SQL.Search.Index` (struct)
- `SQL.Search.Key` (struct)
- `SQL.Search.Query` (struct)
- `SQL.Search.Query.Group` (struct)
- `SQL.Search.Snippet` (struct)
- `SQL.Search.Snippet.Run` (struct)
- `SQL.Search.Words` (struct)
- `SQL.Sectioning` (struct)
- `SQL.Sectioning.Builder` (enum)
- `SQL.Seed` (struct)
- `SQL.Seeds` (struct)
- `SQL.Seeds.Builder` (enum)
- `SQL.Seeds.Iterator` (struct)
- `SQL.Select` (struct)
- `SQL.Select.QueryValue` (typealias)
- `SQL.SelectOf` (typealias)
- `SQL.SelectStatementOf` (typealias)
- `SQL.Selection` (protocol)
- `SQL.Statement` (protocol)
- `SQL.Table` (protocol)
- `SQL.Table.Columns` (typealias)
- `SQL.Tally` (class)
- `SQL.Tally.Sum` (struct)
- `SQL.Transaction` (protocol)
- `SQL.Unreadable` (struct)
- `SQL.Update` (struct)
- `SQL.Update.QueryValue` (typealias)
- `SQL.UpdateOf` (typealias)
- `SQL.Updates` (struct)
- `SQL.Updates.Group` (struct)
- `SQL.Updates.QueryValue` (typealias)
- `SQL.Values` (struct)
- `SQL.Values.From` (typealias)
- `SQL.Where` (struct)
- `SQL.Where.QueryValue` (typealias)
- `SQL.Window` (enum)
- `SQL.Window.Bound` (enum)
- `SQL.Window.Exclusion` (enum)
- `SQL.Window.Frame` (struct)
- `SQL.Window.Function` (struct)
- `SQL.Window.Specification` (struct)
- `SQL.Window.Unit` (enum)
- `SQL.With` (struct)
- `SQL.With.From` (typealias)
- `SQL.With.QueryValue` (typealias)
- `Tagged.QueryOutput` (typealias)
- `Time.Instant.Text` (struct)

### SQL_Interface

- `SQL.Answered` (protocol)
- `SQL.Coordinating` (protocol)
- `SQL.Interface` (protocol)
- `SQL.Operations` (protocol)
- `SQL.Reading` (protocol)
- `SQL.Transacted` (protocol)
- `SQL.Writing` (protocol)

### SQL_Macros

- `Column(_:as:generated:primaryKey:lazyInitializable:)` (macro)
- `Column(_:generated:primaryKey:lazyInitializable:)` (macro)
- `Convert(_:)` (macro)
- `Ephemeral()` (macro)
- `Mapped(_:)` (macro)
- `SQL.Columns.Storage` (enum)
- `Selection(_:)` (macro)
- `Table(_:schema:)` (macro)
- `bind(_:as:)` (macro)
- `matching(_:_:_:except:)` (macro)
- `matching(_:_:_:then:_:)` (macro)
- `sql(_:as:)` (macro)

### SQL_Migrations

- `SQL.Migration` (struct)
- `SQL.Migrator` (struct)
- `SQL.Migrator.Error` (enum)

### SQL_Revision

- `SQL.Revision` (struct)
- `SQL.Revision.Memo` (class)
- `SQL.Revision.Pin` (class)
- `SQL.Revision.Read` (struct)

### SQL_Test_Support

- `Laws` (enum)
- `Laws.Collector` (class)
- `Laws.Lock` (enum)
- `Laws.Plan` (struct)
- `Laws.Row` (struct)
- `Laws.Violation` (struct)
- `SQL.Recording` (class)
- `SQL.Recording.Connection` (struct)
- `SQL.Recording.Dialect` (struct)
- `SQL.Recording.Scope` (enum)

## Laws

- `Laws.absent(_:)`
- `Laws.indexed(of:engine:)`
- `Laws.prompt(of:engine:plan:after:documents:asking:)`
- `Laws.search(of:engine:create:)`
- `Laws.violations(installing:on:schema:)`
- `Laws.violations(observing:)`
- `Laws.violations(of:)`
- `Laws.violations(of:locked:)`
- `Laws.violations(of:snapshot:ignoring:)`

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
