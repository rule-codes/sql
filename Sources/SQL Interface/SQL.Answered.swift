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

            static func answer(
                _ asked: Input,
                _ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable,
                in context: Owner.Context
            ) throws(Failure) -> Output
        }
    }
#endif
