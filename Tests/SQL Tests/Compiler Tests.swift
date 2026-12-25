#if os(macOS) || os(Linux)
    import Compiler_Test_Support
    import Foundation
    import Testing

    @Suite struct `Compiler Tests` {
        static let refused = [
            "Page Keyless.swift",
            "Page Distinct.swift",
            "Page Joined.swift",
            "Page Grouped.swift",
            "Page Ordered.swift",
            "Page Compound By.swift",
            "Page Compound Key.swift",
            "Page Compound Unique.swift",
            "Page Start Without Key.swift",
        ]

        static let forgotten = [
            "Mapped Field Missing In Record.swift",
            "Mapped Field Missing In Value.swift",
        ]

        static func typecheck(_ names: [String], beside shared: String = "Page Tables.swift") throws -> Compiler.Run {
            let products = try Compiler.Products(holding: "SQL", above: Bundle.module)
            let fixtures = try #require(Bundle.module.resourceURL).appendingPathComponent("Fixtures")
            return try Compiler.run(
                [
                    "-typecheck",
                    "-wmo",
                    "-swift-version", "6",
                    "-enable-upcoming-feature", "MemberImportVisibility",
                    "-enable-experimental-feature", "Lifetimes",
                    "-module-name", "Proof",
                ] + products.search + products.plugins(["SQL Macros Implementation"])
                    + ([shared] + names).map { fixtures.appendingPathComponent($0).path }
            )
        }
    }

    extension `Compiler Tests` {
        @Test func `a page whose order is unique compiles`() throws {
            let run = try Self.typecheck(["Page Stated.swift"])
            #expect(run.succeeded, "\(run.output)")
        }

        @Test func `a page without a known unique order, of a compound select, or from a start without its key does not compile`() throws {
            let run = try Self.typecheck(Self.refused)
            #expect(run.resolved && run.rejected, "\(run.output)")
            let errors = run.output.split(separator: "\n").filter { $0.contains(": error: ") }
            for name in Self.refused {
                #expect(errors.contains { $0.contains("/\(name):") }, "\(name) compiles")
            }
            #expect(errors.allSatisfy { error in Self.refused.contains { error.contains("/\($0):") } }, "\(run.output)")
        }

        @Test func `a mapping whose record and value name the same fields compiles`() throws {
            let run = try Self.typecheck(["Mapped Stated.swift"], beside: "Mapped Values.swift")
            #expect(run.succeeded, "\(run.output)")
        }

        @Test func `a field forgotten in the record or in the value does not compile, also one with a default`() throws {
            for name in Self.forgotten {
                let run = try Self.typecheck([name], beside: "Mapped Values.swift")
                #expect(run.resolved && run.rejected, "\(name) compiles: \(run.output)")
            }
        }
    }
#endif
