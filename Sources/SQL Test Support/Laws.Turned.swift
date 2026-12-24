import SQL

extension Laws {
    enum Turned {}
}

extension Laws.Turned {
    static let statements: [ISO.`9075`.`2`.Fragment] = [
        #"CREATE TABLE "sql_page_laws_entries" ("id" INTEGER PRIMARY KEY, "due" INTEGER NOT NULL, "seen" INTEGER, "list" TEXT NOT NULL)"#,
        #"CREATE TABLE "sql_page_laws_words" ("name" TEXT NOT NULL PRIMARY KEY, "due" INTEGER NOT NULL)"#,
        #"CREATE TABLE "sql_page_laws_places" ("shelf" TEXT NOT NULL, "slot" INTEGER NOT NULL, "due" INTEGER NOT NULL, PRIMARY KEY ("shelf", "slot"))"#,
        #"CREATE TABLE "sql_page_laws_marks" ("list" TEXT NOT NULL, "entry" INTEGER NOT NULL)"#,
    ]
}
