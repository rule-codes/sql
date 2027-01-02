#if Interface
    public import Interface
    public import SQL
    public import SQL_Interface

    extension Laws {
        public static func interface<Owner: SQL.Interface>(_: Owner.Type, in context: Owner.Context) -> [Violation]
        where Owner.Structure.Members.Children == Void {
            let collector = Collector()
            let asked = Asked(context)
            _ = Owner(over: SQL.Recording(), in: { asked.answer() })
            collector.expect("an interface over a database asks for no context before a call", asked.count, 0)
            return collector.violations
        }

        public static func operations<Operations: SQL.Operations>(_: Operations.Type, in context: Operations.Owner.Context) -> [Violation] {
            let collector = Collector()
            let asked = Asked(context)
            _ = Operations.functions(over: SQL.Recording(), in: { asked.answer() })
            collector.expect("the operations of an interface ask for no context before a call", asked.count, 0)
            return collector.violations
        }

        public static func operation<Operation: SQL.Answered>(
            _: Operation.Type,
            _ input: Operation.Input,
            in context: Operation.Owner.Context,
            of owner: (SQL.Recording, @escaping @Sendable () -> Operation.Owner.Context) -> Operation.Owner
        ) async -> [Violation] {
            let collector = Collector()
            let asked = Asked(context)
            _ = Operation.function(over: SQL.Recording(), in: { asked.answer() })
            collector.expect("an operation asks for no context before a call", asked.count, 0)
            let calls = Asked(context)
            let owner = owner(SQL.Recording(), { calls.answer() })
            let made = calls.count
            for call in 1...2 {
                _ = await outcome { () async throws(Operation.Failure) in try await Operation.run(owner, input) }
                collector.expect("an operation asks for its context once in each call", calls.count - made, call)
            }
            return collector.violations
        }

        public static func reading<Operation: SQL.Reading>(
            _: Operation.Type,
            _ asked: Operation.Input,
            of owner: (SQL.Recording) -> Operation.Owner
        ) async -> [Violation] {
            let collector = Collector()
            let (_, scopes) = await call(Operation.self, asked, of: owner)
            collector.expect("a reading operation is one read of the database", scopes, [.read])
            return collector.violations
        }

        public static func writing<Operation: SQL.Writing>(
            _: Operation.Type,
            _ asked: Operation.Input,
            of owner: (SQL.Recording) -> Operation.Owner
        ) async -> [Violation] {
            let collector = Collector()
            let (_, scopes) = await call(Operation.self, asked, of: owner)
            collector.expect("a writing operation is one write of the database", scopes, [.write])
            return collector.violations
        }

        public static func refusal<Operation: SQL.Transacted>(
            of _: Operation.Type,
            _ asked: Operation.Input,
            _ error: ISO.`9075`.`3`.Error,
            by owner: (SQL.Recording) -> Operation.Owner
        ) async -> [Violation] {
            let collector = Collector()
            let (told, _) = await call(Operation.self, asked, failing: error, of: owner)
            collector.expect("an operation tells an error of its database as its own failure", told, "\(Operation.failure(Operation.Thrown(error)))")
            return collector.violations
        }

        public static func coordination<Operation: SQL.Coordinating>(
            _: Operation.Type,
            _ asked: Operation.Input,
            in context: Operation.Owner.Context,
            of owner: (SQL.Recording) -> Operation.Owner
        ) async -> [Violation] {
            let collector = Collector()
            let database = SQL.Recording()
            let told = await outcome { () async throws(Operation.Failure) in try await Operation.answer(asked, over: database, in: context) }
            let (called, scopes) = await call(Operation.self, asked, of: owner)
            collector.expect("a coordinating operation answers as its own answer does", called, told)
            collector.expect("a coordinating operation runs the transactions of its own answer", scopes, database.scopes)
            return collector.violations
        }

        private static func call<Operation: SQL.Answered>(
            _: Operation.Type,
            _ asked: Operation.Input,
            failing error: ISO.`9075`.`3`.Error? = nil,
            of owner: (SQL.Recording) -> Operation.Owner
        ) async -> (told: String, scopes: [SQL.Recording.Scope]) {
            let database = SQL.Recording()
            if let error { database.fail(error) }
            let owner = owner(database)
            let told = await outcome { () async throws(Operation.Failure) in try await Operation.run(owner, asked) }
            return (told, database.scopes)
        }

        private static func outcome<Value, Failure: Swift.Error>(_ body: () async throws(Failure) -> Value) async -> String {
            do throws(Failure) {
                return "\(try await body())"
            } catch {
                return "\(error)"
            }
        }
    }
#endif
