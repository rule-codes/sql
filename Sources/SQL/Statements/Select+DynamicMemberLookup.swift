extension SQL.Select where From: SQL.Table {
    public subscript<
        each C: SQL.Query.Representable,
        each J: SQL.Table,
        S: SQL.Query.Select<(), From, ()>
    >(
        dynamicMember keyPath: KeyPath<From.Type, S>
    ) -> SQL.Select<Columns, From, Joins>
    where Columns == (repeat each C), Joins == (repeat each J) {
        self + project(From.self, through: keyPath)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        each J: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.Type, SQL.Select<C2, From, ()>>
    ) -> SQL.Select<(repeat each C1, C2), From, Joins>
    where Columns == (repeat each C1), Joins == (repeat each J) {
        self + project(From.self, through: keyPath)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        each J: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.Type, SQL.Select<(C2, C3), From, ()>>
    ) -> SQL.Select<(repeat each C1, C2, C3), From, Joins>
    where Columns == (repeat each C1), Joins == (repeat each J) {
        self + project(From.self, through: keyPath)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        C4: SQL.Query.Representable,
        each J: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.Type, SQL.Select<(C2, C3, C4), From, ()>>
    ) -> SQL.Select<(repeat each C1, C2, C3, C4), From, Joins>
    where Columns == (repeat each C1), Joins == (repeat each J) {
        self + project(From.self, through: keyPath)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        C4: SQL.Query.Representable,
        C5: SQL.Query.Representable,
        each J: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.Type, SQL.Select<(C2, C3, C4, C5), From, ()>>
    ) -> SQL.Select<(repeat each C1, C2, C3, C4, C5), From, Joins>
    where Columns == (repeat each C1), Joins == (repeat each J) {
        self + project(From.self, through: keyPath)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.Type, SQL.Select<C2, From, J2>>
    ) -> SQL.Select<(repeat each C1, C2), From, (repeat each J1, J2)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self + project(From.self, through: keyPath)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.Type, SQL.Select<(C2, C3), From, J2>>
    ) -> SQL.Select<(repeat each C1, C2, C3), From, (repeat each J1, J2)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self + project(From.self, through: keyPath)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        C4: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.Type, SQL.Select<(C2, C3, C4), From, J2>>
    ) -> SQL.Select<(repeat each C1, C2, C3, C4), From, (repeat each J1, J2)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self + project(From.self, through: keyPath)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        C4: SQL.Query.Representable,
        C5: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.Type, SQL.Select<(C2, C3, C4, C5), From, J2>>
    ) -> SQL.Select<(repeat each C1, C2, C3, C4, C5), From, (repeat each J1, J2)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self + project(From.self, through: keyPath)
    }

    public subscript<
        each C: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table,
        J3: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.Type, SQL.Select<(), From, (J2, J3)>>
    ) -> SQL.Select<(repeat each C), From, (repeat each J1, J2, J3)>
    where Columns == (repeat each C), Joins == (repeat each J1) {
        self + project(From.self, through: keyPath)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table,
        J3: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.Type, SQL.Select<C2, From, (J2, J3)>>
    ) -> SQL.Select<(repeat each C1, C2), From, (repeat each J1, J2, J3)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self + project(From.self, through: keyPath)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table,
        J3: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.Type, SQL.Select<(C2, C3), From, (J2, J3)>>
    ) -> SQL.Select<(repeat each C1, C2, C3), From, (repeat each J1, J2, J3)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self + project(From.self, through: keyPath)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        C4: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table,
        J3: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.Type, SQL.Select<(C2, C3, C4), From, (J2, J3)>>
    ) -> SQL.Select<(repeat each C1, C2, C3, C4), From, (repeat each J1, J2, J3)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self + project(From.self, through: keyPath)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        C4: SQL.Query.Representable,
        C5: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table,
        J3: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.Type, SQL.Select<(C2, C3, C4, C5), From, (J2, J3)>>
    ) -> SQL.Select<(repeat each C1, C2, C3, C4, C5), From, (repeat each J1, J2, J3)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self + project(From.self, through: keyPath)
    }
}

extension SQL.Select where From: SQL.Draft {
    public subscript<
        each C: SQL.Query.Representable,
        each J: SQL.Table,
        S: SQL.Query.Select<(), From.SourceTable, ()>
    >(
        dynamicMember keyPath: KeyPath<From.SourceTable.Type, S>
    ) -> SQL.Select<Columns, From, Joins>
    where Columns == (repeat each C), Joins == (repeat each J) {
        self
            + SQL.Select<(), From, ()>(clauses: project(From.SourceTable.self, through: keyPath).asSelect().clauses)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        each J: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.SourceTable.Type, SQL.Select<C2, From.SourceTable, ()>>
    ) -> SQL.Select<(repeat each C1, C2), From, Joins>
    where Columns == (repeat each C1), Joins == (repeat each J) {
        self
            + SQL.Select<C2, From, ()>(clauses: project(From.SourceTable.self, through: keyPath).clauses)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        each J: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<
            From.SourceTable.Type, SQL.Select<(C2, C3), From.SourceTable, ()>
        >
    ) -> SQL.Select<(repeat each C1, C2, C3), From, Joins>
    where Columns == (repeat each C1), Joins == (repeat each J) {
        self
            + SQL.Select<(C2, C3), From, ()>(clauses: project(From.SourceTable.self, through: keyPath).clauses)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        C4: SQL.Query.Representable,
        each J: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<
            From.SourceTable.Type, SQL.Select<(C2, C3, C4), From.SourceTable, ()>
        >
    ) -> SQL.Select<(repeat each C1, C2, C3, C4), From, Joins>
    where Columns == (repeat each C1), Joins == (repeat each J) {
        self
            + SQL.Select<(C2, C3, C4), From, ()>(clauses: project(From.SourceTable.self, through: keyPath).clauses)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        C4: SQL.Query.Representable,
        C5: SQL.Query.Representable,
        each J: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<
            From.SourceTable.Type, SQL.Select<(C2, C3, C4, C5), From.SourceTable, ()>
        >
    ) -> SQL.Select<(repeat each C1, C2, C3, C4, C5), From, Joins>
    where Columns == (repeat each C1), Joins == (repeat each J) {
        self
            + SQL.Select<(C2, C3, C4, C5), From, ()>(clauses: project(From.SourceTable.self, through: keyPath).clauses)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.SourceTable.Type, SQL.Select<C2, From.SourceTable, J2>>
    ) -> SQL.Select<(repeat each C1, C2), From, (repeat each J1, J2)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self
            + SQL.Select<C2, From, J2>(clauses: project(From.SourceTable.self, through: keyPath).clauses)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<
            From.SourceTable.Type, SQL.Select<(C2, C3), From.SourceTable, J2>
        >
    ) -> SQL.Select<(repeat each C1, C2, C3), From, (repeat each J1, J2)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self
            + SQL.Select<(C2, C3), From, J2>(clauses: project(From.SourceTable.self, through: keyPath).clauses)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        C4: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<
            From.SourceTable.Type, SQL.Select<(C2, C3, C4), From.SourceTable, J2>
        >
    ) -> SQL.Select<(repeat each C1, C2, C3, C4), From, (repeat each J1, J2)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self
            + SQL.Select<(C2, C3, C4), From, J2>(clauses: project(From.SourceTable.self, through: keyPath).clauses)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        C4: SQL.Query.Representable,
        C5: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<
            From.SourceTable.Type, SQL.Select<(C2, C3, C4, C5), From.SourceTable, J2>
        >
    ) -> SQL.Select<(repeat each C1, C2, C3, C4, C5), From, (repeat each J1, J2)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self
            + SQL.Select<(C2, C3, C4, C5), From, J2>(clauses: project(From.SourceTable.self, through: keyPath).clauses)
    }

    public subscript<
        each C: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table,
        J3: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<
            From.SourceTable.Type, SQL.Select<(), From.SourceTable, (J2, J3)>
        >
    ) -> SQL.Select<(repeat each C), From, (repeat each J1, J2, J3)>
    where Columns == (repeat each C), Joins == (repeat each J1) {
        self
            + SQL.Select<(), From, (J2, J3)>(clauses: project(From.SourceTable.self, through: keyPath).clauses)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table,
        J3: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<
            From.SourceTable.Type, SQL.Select<C2, From.SourceTable, (J2, J3)>
        >
    ) -> SQL.Select<(repeat each C1, C2), From, (repeat each J1, J2, J3)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self
            + SQL.Select<C2, From, (J2, J3)>(clauses: project(From.SourceTable.self, through: keyPath).clauses)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table,
        J3: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<
            From.SourceTable.Type, SQL.Select<(C2, C3), From.SourceTable, (J2, J3)>
        >
    ) -> SQL.Select<(repeat each C1, C2, C3), From, (repeat each J1, J2, J3)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self
            + SQL.Select<(C2, C3), From, (J2, J3)>(clauses: project(From.SourceTable.self, through: keyPath).clauses)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        C4: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table,
        J3: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<
            From.SourceTable.Type, SQL.Select<(C2, C3, C4), From.SourceTable, (J2, J3)>
        >
    ) -> SQL.Select<(repeat each C1, C2, C3, C4), From, (repeat each J1, J2, J3)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self
            + SQL.Select<(C2, C3, C4), From, (J2, J3)>(clauses: project(From.SourceTable.self, through: keyPath).clauses)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        C4: SQL.Query.Representable,
        C5: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table,
        J3: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<
            From.SourceTable.Type, SQL.Select<(C2, C3, C4, C5), From.SourceTable, (J2, J3)>
        >
    ) -> SQL.Select<(repeat each C1, C2, C3, C4, C5), From, (repeat each J1, J2, J3)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self
            + SQL.Select<(C2, C3, C4, C5), From, (J2, J3)>(clauses: project(From.SourceTable.self, through: keyPath).clauses)
    }
}
