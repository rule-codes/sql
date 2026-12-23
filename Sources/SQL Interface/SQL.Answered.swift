#if Interface
    public import ISO_9075_Call_Level_Interface
    public import Interface
    public import SQL

    extension SQL {
        public protocol Answered: Interface::Interface.Operation.Asynchronous
        where Owner: SQL.Interface, Input: Sendable, Output: Copyable & Sendable, Failure: SQL.Failure {
            associatedtype Thrown: SQL.Failure = Failure

            static func function(
                over database: some ISO.`9075`.Database,
                in context: @escaping @Sendable () -> Owner.Context
            ) -> Function

            static func answer(
                _ asked: Input,
                _ connection: borrowing some SQL.Connection,
                in context: Owner.Context
            ) throws(Thrown) -> Output

            static func failure(_ thrown: Thrown) -> Failure
        }
    }

    extension SQL.Answered where Owner.Context == Void {
        public static func function(over database: some ISO.`9075`.Database) -> Function {
            function(over: database, in: {})
        }
    }

    extension SQL.Answered where Thrown == Failure {
        public static func failure(_ thrown: Thrown) -> Failure { thrown }
    }

    extension SQL.Answered where Thrown == ISO.`9075`.Error {
        public static func failure(_ thrown: Thrown) -> Failure { Failure(thrown) }
    }

    extension SQL.Answered where Thrown == Failure, Failure == ISO.`9075`.Error {
        public static func failure(_ thrown: Thrown) -> Failure { thrown }
    }
#endif
