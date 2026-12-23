#if Interface
    public import ISO_9075_Call_Level_Interface
    public import Interface
    public import SQL

    extension SQL {
        public protocol Coordinating: SQL.Answered {
            static func answer(
                _ asked: Input,
                over database: some ISO.`9075`.Database,
                in context: Owner.Context
            ) async throws(Failure) -> Output
        }
    }

    extension SQL.Coordinating {
        public static func function(
            over database: some ISO.`9075`.Database,
            in context: @escaping @Sendable () -> Owner.Context
        ) -> Function {
            function { (asked: Input) async throws(Failure) -> Output in
                try await answer(asked, over: database, in: context())
            }
        }
    }
#endif
