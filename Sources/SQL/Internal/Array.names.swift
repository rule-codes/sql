extension [String] {
    static func names<each Column: _TableColumnExpression>(of columns: repeat each Column) -> Self {
        var names = Self()
        for column in repeat each columns {
            names.append(contentsOf: column._names)
        }
        return names
    }
}
