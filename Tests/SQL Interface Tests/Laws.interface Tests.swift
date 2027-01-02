#if Interface
    import ISO_9075_3
    import Interface
    import SQL
    import SQL_Interface
    import SQL_Test_Support
    import Testing

    @Interface
    struct Till: Till.Interface, Sendable {
        protocol Interface {
            func peek() async throws(Refusal) -> Int
            func put() async throws(Refusal) -> Int
            func count() async throws(Refusal) -> Int
            func swap() async throws(Refusal) -> Int
        }
    }

    extension Till: SQL.Interface {}

    extension Till.Peek: SQL.Reading {
        static func answer(_: Input, _: borrowing some SQL.Connection, in _: Void) throws(Refusal) -> Int { 1 }

        static func function(over database: some ISO.`9075`.`3`.Database, in _: @escaping @Sendable () -> Void) -> Function {
            function { (_: Input) async throws(Refusal) -> Int in
                do throws(ISO.`9075`.`3`.Error) { return try await Int(clamping: database.execute("SELECT 1")) } catch { throw .unsigned }
            }
        }
    }

    extension Till.Put: SQL.Writing {
        static func answer(_: Input, _: borrowing some SQL.Connection, in _: Void) throws(Refusal) -> Int { 1 }

        static func function(over _: some ISO.`9075`.`3`.Database, in _: @escaping @Sendable () -> Void) -> Function {
            function { (_: Input) async throws(Refusal) -> Int in 1 }
        }
    }

    extension Till.Count: SQL.Coordinating {
        static func answer(_: Input, over _: some ISO.`9075`.`3`.Database, in _: Void) async throws(Refusal) -> Int { 1 }

        static func function(over database: some ISO.`9075`.`3`.Database, in _: @escaping @Sendable () -> Void) -> Function {
            function { (_: Input) async throws(Refusal) -> Int in
                _ = await database.reachable
                return 2
            }
        }
    }

    extension Till.Swap: SQL.Answered {
        static func function(over _: some ISO.`9075`.`3`.Database, in context: @escaping @Sendable () -> Void) -> Function {
            let context: Void = context()
            return function { (_: Input) async throws(Refusal) -> Int in "\(context)".count }
        }
    }

    @Suite struct `Laws.interface Tests` {
        static let signed: @Sendable (SQL.Recording) -> Counter = { Counter(over: $0, in: { "Ada" }) }

        @Test func `an interface over a database, its operations and each of them ask for a context in a call only`() async {
            #expect(Laws.interface(Counter.self, in: nil) == [])
            #expect(Laws.interface(Ledger.self, in: ()) == [])
            #expect(Laws.operations(Counter.Structure.Operations.self, in: nil) == [])
            #expect(Laws.operations(Office.Structure.Operations.self, in: ()) == [])
            #expect(await Laws.operation(Counter.Count.self, .init(), in: nil, of: { Counter(over: $0, in: $1) }) == [])
            #expect(await Laws.operation(Counter.Add.self, .init(amount: 1), in: "Ada", of: { Counter(over: $0, in: $1) }) == [])
            #expect(await Laws.operation(Desk.Send.self, .init(line: "a"), in: { _ in }, of: { Desk(over: $0, in: $1) }) == [])
        }

        @Test func `an operation that asks for its context when it is made breaks the laws of each interface that holds it`() async {
            #expect(Laws.interface(Till.self, in: ()).map(\.actual) == ["1"])
            #expect(Laws.operations(Till.Structure.Operations.self, in: ()).map(\.actual) == ["1"])
            #expect(
                await Laws.operation(Till.Swap.self, .init(), in: (), of: { Till(over: $0, in: $1) }).map(\.law) == [
                    "an operation asks for no context before a call",
                    "an operation asks for its context once in each call",
                    "an operation asks for its context once in each call",
                ]
            )
        }

        @Test func `a reading operation reads once, a writing one writes once, and each tells its database's error as its own`() async {
            #expect(await Laws.reading(Counter.Count.self, .init(), of: Self.signed) == [])
            #expect(await Laws.writing(Counter.Add.self, .init(amount: 1), of: Self.signed) == [])
            #expect(await Laws.writing(Counter.Add.self, .init(amount: 1), of: { Counter(over: $0, in: { nil }) }) == [])
            #expect(await Laws.refusal(of: Counter.Count.self, .init(), .decoding("lost"), by: Self.signed) == [])
            #expect(await Laws.refusal(of: Counter.Add.self, .init(amount: 1), .decoding("lost"), by: Self.signed) == [])
        }

        @Test func `a coordinating operation answers as its own answer does`() async {
            #expect(await Laws.coordination(Desk.Send.self, .init(line: "hello"), in: { _ in }, of: { Desk(over: $0, in: { { _ in } }) }) == [])
            #expect(await Laws.coordination(Desk.Send.self, .init(line: ""), in: { _ in }, of: { Desk(over: $0, in: { { _ in } }) }) == [])
        }

        @Test func `an operation that goes its own way breaks the laws of its kind`() async {
            #expect(await Laws.reading(Till.Peek.self, .init(), of: { Till(over: $0) }).map(\.law) == ["a reading operation is one read of the database"])
            #expect(await Laws.writing(Till.Put.self, .init(), of: { Till(over: $0) }).map(\.actual) == ["[]"])
            #expect(await Laws.refusal(of: Till.Peek.self, .init(), .decoding("lost"), by: { Till(over: $0) }).map(\.actual) == ["unsigned"])
            #expect(
                await Laws.coordination(Till.Count.self, .init(), in: (), of: { Till(over: $0) }).map(\.law) == [
                    "a coordinating operation answers as its own answer does",
                    "a coordinating operation runs the transactions of its own answer",
                ]
            )
        }
    }
#endif
