#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ISO_9075_3
    import SQL
    import SQL_Migrations
    import SQL_Test_Support
    import Testing

    extension Allocations {
        @Test
        func `A migrator keeps the list of its migrations`() {
            let empty = SQL.Migrator<SQL.Recording>()
            Self.record("SQL.Migrator.register(_:up:)", expected: 1) {
                var migrator = empty
                migrator.register("a") { _ in }
                Benchmark.consume(migrator.migrations.count)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `A migrator with nothing to run writes and renders two statements in one task`() {
            let database = SQL.Recording()
            let migrator = SQL.Migrator<SQL.Recording>()
            let segments: UInt = 2
            let texts: UInt = 3
            let table = segments + texts
            let rendering = texts
            let recorded: UInt = 1
            let names = 1 + texts
            let slab: UInt = 1
            Self.record("SQL.Migrator.migrate(_:)", expected: table + rendering + recorded + names + slab) {
                do throws(SQL.Migrator<SQL.Recording>.Error) {
                    Benchmark.consume(try await migrator.migrate(database))
                } catch {}
            }
            Self.record("SQL.Migrator.migrate(all:on:)", expected: table + rendering + recorded + names + slab) {
                do throws(SQL.Migrator<SQL.Recording>.Error) {
                    Benchmark.consume(try await SQL.Migrator.migrate(all: [migrator], on: database))
                } catch {}
            }
        }
    }
#endif
