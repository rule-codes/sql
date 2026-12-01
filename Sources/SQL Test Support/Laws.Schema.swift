public import ISO_9075_Call_Level_Interface
public import ISO_9075_Information_Schema

extension Laws {
    public static func violations(of schema: ISO.`9075`.Schema, snapshot: String, ignoring ignored: Set<String> = []) -> [Violation] {
        let collector = Collector()
        let kept = ISO.`9075`.Schema(tables: schema.tables.filter { !ignored.contains($0.name) })
        collector.expect("a fresh database holds the committed schema", kept.description, snapshot)
        return collector.violations
    }
}

extension Laws {
    public static let describing: [ISO.`9075`.Fragment] = [
        #"CREATE TABLE "sql_schema_laws_b" ("id" INTEGER PRIMARY KEY, "name" TEXT NOT NULL, "note" TEXT, "count" BIGINT NOT NULL, "ratio" DOUBLE PRECISION, "flag" BOOLEAN NOT NULL, "bytes" \#(ISO.`9075`.Keyword.binaryLargeObject), "at" TIMESTAMP WITH TIME ZONE NOT NULL, "reference" UUID, "amount" NUMERIC, "document" JSON)"#,
        #"CREATE TABLE "sql_schema_laws_a" ("only" TEXT)"#,
    ]

    public static let described = """
        TABLE "sql_schema_laws_a"
          "only" TEXT
        TABLE "sql_schema_laws_b"
          "id" INT NOT NULL
          "name" TEXT NOT NULL
          "note" TEXT
          "count" INT NOT NULL
          "ratio" DOUBLE
          "flag" BOOL NOT NULL
          "bytes" BLOB
          "at" TIMESTAMP NOT NULL
          "reference" UUID
          "amount" DECIMAL
          "document" JSON

        """
}
