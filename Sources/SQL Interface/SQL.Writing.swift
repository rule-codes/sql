#if Interface
    public import ISO_9075_Call_Level_Interface
    public import Interface
    public import SQL

    extension SQL {
        public protocol Writing: SQL.Answered {}
    }

    extension SQL.Writing {
        public static func function<Database: ISO.`9075`.Database>(
            over database: Database,
            in context: @escaping @Sendable () -> Owner.Context
        ) -> Function {
            function { (asked: Input) async throws(Failure) -> Output in
                let context = context()
                return try await database.write(lifting: Failure.self) { (connection: borrowing Database.Connection) throws(Failure) -> Output in
                    try answer(asked, connection, in: context)
                }
            }
        }
    }
#endif
