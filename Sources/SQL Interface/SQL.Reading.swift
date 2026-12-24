#if Interface
    public import ISO_9075_3
    public import Interface
    public import SQL

    extension SQL {
        public protocol Reading: SQL.Transacted {}
    }

    extension SQL.Reading {
        public static func function<Database: ISO.`9075`.`3`.Database>(
            over database: Database,
            in context: @escaping @Sendable () -> Owner.Context
        ) -> Function {
            function { (asked: Input) async throws(Failure) -> Output in
                let context = context()
                do throws(Thrown) {
                    return try await database.read(lifting: Thrown.self) { (connection: borrowing Database.Connection) throws(Thrown) -> Output in
                        try answer(asked, connection, in: context)
                    }
                } catch {
                    throw failure(error)
                }
            }
        }
    }
#endif
