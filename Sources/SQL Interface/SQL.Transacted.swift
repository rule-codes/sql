#if Interface
    public import ISO_9075_Call_Level_Interface
    public import Interface
    public import SQL

    extension SQL {
        public protocol Transacted: SQL.Answered {
            associatedtype Thrown: SQL.Failure = Failure

            static func answer(
                _ asked: Input,
                _ connection: borrowing some SQL.Connection,
                in context: Owner.Context
            ) throws(Thrown) -> Output

            static func failure(_ thrown: Thrown) -> Failure
        }
    }

    extension SQL.Transacted where Thrown == Failure {
        public static func failure(_ thrown: Thrown) -> Failure { thrown }
    }

    extension SQL.Transacted where Thrown == ISO.`9075`.Error {
        public static func failure(_ thrown: Thrown) -> Failure { Failure(thrown) }
    }

    extension SQL.Transacted where Thrown == Failure, Failure == ISO.`9075`.Error {
        public static func failure(_ thrown: Thrown) -> Failure { thrown }
    }
#endif
