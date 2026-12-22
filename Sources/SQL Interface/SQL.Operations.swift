#if Interface
    public import ISO_9075_Call_Level_Interface
    public import Interface
    public import SQL

    extension SQL {
        public protocol Operations: Interface::Interface.List.Operations where Owner: SQL.Interface {
            static func functions(
                over database: some ISO.`9075`.Database,
                in context: @escaping @Sendable () -> Owner.Context
            ) -> Functions
        }
    }

    extension Interface::Interface.Empty: SQL.Operations where Owner: SQL.Interface {
        public static func functions(
            over _: some ISO.`9075`.Database,
            in _: @escaping @Sendable () -> Owner.Context
        ) {}
    }

    extension Interface::Interface.Cons: SQL.Operations
    where Head: SQL.Answered, Tail: SQL.Operations, Tail.Owner == Head.Owner {
        public static func functions(
            over database: some ISO.`9075`.Database,
            in context: @escaping @Sendable () -> Head.Owner.Context
        ) -> (Head.Function, Tail.Functions) {
            (Head.function(over: database, in: context), Tail.functions(over: database, in: context))
        }
    }
#endif
