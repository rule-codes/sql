#if Interface
    import ISO_9075_3
    import Interface
    import SQL
    import SQL_Interface
    import SQL_Test_Support
    import Testing

    enum Refusal: Swift.Error, Equatable { case unsigned, unavailable }

    extension Refusal: SQL.Failure {
        init(_: ISO.`9075`.`3`.Error) { self = .unavailable }
    }

    @Interface
    struct Counter: Counter.Interface, Sendable {
        protocol Interface {
            func count() async throws(Refusal) -> Int
            func add(amount: Int) async throws(Refusal) -> String
        }
    }

    extension Counter: SQL.Interface { typealias Context = String? }

    extension Counter.Count: SQL.Reading {
        static func answer(_: Input, _ connection: borrowing some SQL.Connection, in _: String?) throws(ISO.`9075`.`3`.Error) -> Int {
            try SQL.Expression<Int>("SELECT 1").fetch.one(connection) ?? 0
        }
    }

    extension Counter.Add: SQL.Writing {
        static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in holder: String?) throws(Refusal) -> String {
            guard let holder else { throw .unsigned }
            return "\(holder) \(asked.amount)"
        }
    }

    @Interface
    struct Office: Office.Interface, Sendable {
        protocol Interface {
            func open() async throws(Refusal) -> Int
            var counter: Counter { get }
            var spare: Counter { get }
        }
    }

    extension Office: SQL.Interface {}

    extension Office.Open: SQL.Reading {
        static func answer(_: Input, _ connection: borrowing some SQL.Connection, in _: Void) throws(ISO.`9075`.`3`.Error) -> Int {
            try SQL.Expression<Int>("SELECT 1").fetch.one(connection) ?? 0
        }
    }

    @Interface
    struct Desk: Desk.Interface, Sendable {
        protocol Interface {
            func send(line: String) async throws(Refusal) -> Int
        }
    }

    extension Desk: SQL.Interface { typealias Context = @Sendable (String) async -> Void }

    extension Desk.Send: SQL.Coordinating {
        static func answer(
            _ asked: Input,
            over database: some ISO.`9075`.`3`.Database,
            in tell: @escaping @Sendable (String) async -> Void
        ) async throws(Refusal) -> Int {
            guard !asked.line.isEmpty else { throw .unsigned }
            let kept = try await Counter(over: database, in: { "Ada" }).add(amount: 1)
            let count = try await Counter(over: database, in: { nil }).count()
            await tell("\(kept): \(asked.line)")
            return count
        }
    }

    @Interface
    struct Ledger: Ledger.Interface, Sendable {
        protocol Interface {
            func total() async throws(ISO.`9075`.`3`.Error) -> Int
        }
    }

    extension Ledger: SQL.Interface {}

    extension Ledger.Total: SQL.Reading {
        static func answer(_: Input, _ connection: borrowing some SQL.Connection, in _: Void) throws(ISO.`9075`.`3`.Error) -> Int {
            try SQL.Expression<Int>("SELECT 1").fetch.one(connection) ?? 0
        }
    }

    actor Told {
        var lines: [String] = []
        func tell(_ line: String) { lines.append(line) }
    }

    @Suite struct `SQL.Interface Tests` {
        @Test func `a coordinating operation runs its own transactions, and works before and after them`() async throws {
            let recording = SQL.Recording()
            recording.script([.init(["count": .int(4)])])
            let told = Told()
            let desk = Desk(over: recording, in: { { await told.tell($0) } })
            await #expect(throws: Refusal.unsigned) { try await desk.send(line: "") }
            #expect(recording.scopes == [])
            #expect(try await desk.send(line: "hello") == 4)
            #expect(recording.scopes == [.write, .read])
            #expect(await told.lines == ["Ada 1: hello"])
        }

        @Test func `an operation of an interface with children is answered by itself`() async throws {
            let recording = SQL.Recording()
            recording.script([.init(["count": .int(7)])])
            let office = Office(
                open: Office.Open.function(over: recording),
                counter: Counter(over: recording, in: { "Ada" }),
                spare: Counter(over: recording, in: { "Bo" })
            )
            #expect(try await office.open() == 7)
            #expect(try await office.counter.add(amount: 2) == "Ada 2")
            #expect(try await office.spare.add(amount: 3) == "Bo 3")
            #expect(recording.scopes == [.read, .write, .write])
        }

        @Test func `a reading operation is one read, a writing one is one write`() async throws {
            let recording = SQL.Recording()
            recording.script([.init(["count": .int(4)])])
            let counter = Counter(over: recording, in: { "Ada" })
            #expect(try await counter.count() == 4)
            #expect(try await counter.add(amount: 2) == "Ada 2")
            #expect(recording.scopes == [.read, .write])
        }

        @Test func `an operation refuses by its own error, and a database error becomes one`() async {
            let recording = SQL.Recording()
            await #expect(throws: Refusal.unsigned) { try await Counter(over: recording, in: { nil }).add(amount: 1) }
            recording.fail(.decoding("lost"))
            await #expect(throws: Refusal.unavailable) { try await Counter(over: recording, in: { nil }).count() }
        }

        @Test func `an interface without a context is built over the database alone, and passes its database error on`() async throws {
            let recording = SQL.Recording()
            recording.script([.init(["count": .int(5)])])
            let ledger = Ledger(over: recording)
            #expect(try await ledger.total() == 5)
            recording.fail(.decoding("lost"))
            await #expect(throws: ISO.`9075`.`3`.Error.decoding("lost")) { try await ledger.total() }
        }

        @Test func `a database that is not there yet is a database error, and one that came answers`() async throws {
            let recording = SQL.Recording()
            recording.script([.init(["count": .int(4)])])
            await #expect(throws: Refusal.unavailable) { try await Counter(over: SQL.Awaited { nil as SQL.Recording? }, in: { nil }).count() }
            #expect(try await Counter(over: SQL.Awaited { recording }, in: { nil }).count() == 4)
        }
    }
#endif
