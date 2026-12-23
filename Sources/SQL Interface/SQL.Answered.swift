#if Interface
    public import ISO_9075_Call_Level_Interface
    public import Interface
    public import SQL

    extension SQL {
        public protocol Answered: Interface::Interface.Operation.Asynchronous
        where Owner: SQL.Interface, Input: Sendable, Output: Copyable & Sendable, Failure: SQL.Failure {
            static func function(
                over database: some ISO.`9075`.Database,
                in context: @escaping @Sendable () -> Owner.Context
            ) -> Function
        }
    }

    extension SQL.Answered where Owner.Context == Void {
        public static func function(over database: some ISO.`9075`.Database) -> Function {
            function(over: database, in: {})
        }
    }
#endif
