#if Interface
    public import ISO_9075_Call_Level_Interface
    public import Interface
    public import SQL

    extension SQL {
        public protocol Interface: Interface::Interface.Structured
        where Structure.Operations: SQL.Operations {
            associatedtype Context: Sendable = Void
        }
    }

    extension SQL.Interface where Structure.Members.Children == Void {
        public init(
            over database: some ISO.`9075`.Database,
            in context: @escaping @Sendable () -> Context
        ) {
            self.init(functions: Structure.Operations.functions(over: database, in: context), children: ())
        }
    }

    extension SQL.Interface where Context == Void, Structure.Members.Children == Void {
        public init(over database: some ISO.`9075`.Database) {
            self.init(over: database, in: {})
        }
    }
#endif
