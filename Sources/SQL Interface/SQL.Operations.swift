#if Interface
    public import ISO_9075_3
    public import Interface
    public import SQL

    extension SQL {
        public protocol Operations: Interface::Interface.List.Operations where Owner: SQL.Interface {
            static func functions(
                over database: some ISO.`9075`.`3`.Database,
                in context: @escaping @Sendable () -> Owner.Context
            ) -> Functions
        }
    }

    extension Interface::Interface.Empty: SQL.Operations where Owner: SQL.Interface {
        public static func functions(
            over _: some ISO.`9075`.`3`.Database,
            in _: @escaping @Sendable () -> Owner.Context
        ) {}
    }

    extension Interface::Interface.Cons: SQL.Operations
    where Head: SQL.Answered, Tail: SQL.Operations, Tail.Owner == Head.Owner {
        public static func functions(
            over database: some ISO.`9075`.`3`.Database,
            in context: @escaping @Sendable () -> Head.Owner.Context
        ) -> Interface::Interface.Values<Head.Function, Tail.Functions> {
            .init(Head.function(over: database, in: context), Tail.functions(over: database, in: context))
        }
    }

    extension Interface::Interface.Join: SQL.Operations
    where Left: SQL.Operations, Right: SQL.Operations, Right.Owner == Left.Owner {
        public static func functions(
            over database: some ISO.`9075`.`3`.Database,
            in context: @escaping @Sendable () -> Left.Owner.Context
        ) -> Interface::Interface.Values<Left.Functions, Right.Functions> {
            .init(Left.functions(over: database, in: context), Right.functions(over: database, in: context))
        }
    }
#endif
