import ISO_9075_2
import SQL
import SQL_Macros
import Testing

@Table
struct Measure {
    let id: Int
    var a: Int
    var b: Int
    var o: Int?
    var f: Bool
    var g: Bool
    var s: String
}

private func sql(_ fragment: ISO.`9075`.`2`.Fragment) throws(ISO.`9075`.`2`.Value.Failure) -> String {
    try Numbered().render(fragment).sql
}

private var a: SQL.Columns.Stored<Measure, Int> { Measure.columns.a }
private var b: SQL.Columns.Stored<Measure, Int> { Measure.columns.b }
private var o: SQL.Columns.Stored<Measure, Int?> { Measure.columns.o }
private var f: SQL.Columns.Stored<Measure, Bool> { Measure.columns.f }
private var g: SQL.Columns.Stored<Measure, Bool> { Measure.columns.g }
private var s: SQL.Columns.Stored<Measure, String> { Measure.columns.s }

@Suite struct `_Null Tests` {
    @Test func `ordering operators and their named forms render the comparison`() throws {
        #expect(try sql((a < b).fragment) == #"("measure"."a") < ("measure"."b")"#)
        #expect(try sql((a > b).fragment) == #"("measure"."a") > ("measure"."b")"#)
        #expect(try sql((a <= b).fragment) == #"("measure"."a") <= ("measure"."b")"#)
        #expect(try sql((a >= b).fragment) == #"("measure"."a") >= ("measure"."b")"#)
        #expect(try sql((a.lt(b)).fragment) == #"("measure"."a") < ("measure"."b")"#)
        #expect(try sql((a.gt(b)).fragment) == #"("measure"."a") > ("measure"."b")"#)
        #expect(try sql((a.lte(b)).fragment) == #"("measure"."a") <= ("measure"."b")"#)
        #expect(try sql((a.gte(b)).fragment) == #"("measure"."a") >= ("measure"."b")"#)
    }

    @Test func `equality over an optional column takes the wrapped and the optional`() throws {
        #expect(try sql((o.eq(b)).fragment) == #"("measure"."o") = ("measure"."b")"#)
        #expect(try sql((o.neq(b)).fragment) == #"("measure"."o") <> ("measure"."b")"#)
        #expect(try sql((o.eq(o)).fragment) == #"("measure"."o") = ("measure"."o")"#)
        #expect(try sql((o.neq(o)).fragment) == #"("measure"."o") <> ("measure"."o")"#)
        #expect(try sql((o.is(o)).fragment) == #"("measure"."o") IS NOT DISTINCT FROM ("measure"."o")"#)
        #expect(try sql((o.isNot(o)).fragment) == #"("measure"."o") IS DISTINCT FROM ("measure"."o")"#)
        #expect(try sql((a.is(b)).fragment) == #"("measure"."a") IS NOT DISTINCT FROM ("measure"."b")"#)
        #expect(try sql((a.isNot(b)).fragment) == #"("measure"."a") IS DISTINCT FROM ("measure"."b")"#)
    }

    @Test func `boolean operators render AND, OR and NOT`() throws {
        #expect(try sql((f && g).fragment) == #"("measure"."f") AND ("measure"."g")"#)
        #expect(try sql((f || g).fragment) == #"("measure"."f") OR ("measure"."g")"#)
        #expect(try sql((f.and(g)).fragment) == #"("measure"."f") AND ("measure"."g")"#)
        #expect(try sql((f.or(g)).fragment) == #"("measure"."f") OR ("measure"."g")"#)
        #expect(try sql((!f).fragment) == #"NOT ("measure"."f")"#)
        #expect(try sql((f.not()).fragment) == #"NOT ("measure"."f")"#)
    }

    @Test func `arithmetic operators render infix and prefix signs`() throws {
        #expect(try sql((a + b).fragment) == #"("measure"."a") + ("measure"."b")"#)
        #expect(try sql((a - b).fragment) == #"("measure"."a") - ("measure"."b")"#)
        #expect(try sql((a * b).fragment) == #"("measure"."a") * ("measure"."b")"#)
        #expect(try sql((a / b).fragment) == #"("measure"."a") / ("measure"."b")"#)
        #expect(try sql((-a).fragment) == #"-("measure"."a")"#)
        #expect(try sql((+a).fragment) == #"+("measure"."a")"#)
    }

    @Test func `integer operators render the bit operations`() throws {
        #expect(try sql((a % b).fragment) == #"("measure"."a") % ("measure"."b")"#)
        #expect(try sql((a & b).fragment) == #"("measure"."a") & ("measure"."b")"#)
        #expect(try sql((a | b).fragment) == #"("measure"."a") | ("measure"."b")"#)
        #expect(try sql((a << b).fragment) == #"("measure"."a") << ("measure"."b")"#)
        #expect(try sql((a >> b).fragment) == #"("measure"."a") >> ("measure"."b")"#)
        #expect(try sql((~a).fragment) == #"~("measure"."a")"#)
    }

    @Test func `text concatenates with the SQL operator`() throws {
        #expect(try sql((s + s).fragment) == #"("measure"."s") || ("measure"."s")"#)
    }

    @Test func `assigning operators replace the expression with the operation`() throws {
        var sum = SQL.Expression<Int>(a.fragment)
        sum = SQL.Expression<Int>(a.fragment)
        sum += b
        #expect(try sql((sum).fragment) == #"("measure"."a") + ("measure"."b")"#)
        sum = SQL.Expression<Int>(a.fragment)
        sum -= b
        #expect(try sql((sum).fragment) == #"("measure"."a") - ("measure"."b")"#)
        sum = SQL.Expression<Int>(a.fragment)
        sum *= b
        #expect(try sql((sum).fragment) == #"("measure"."a") * ("measure"."b")"#)
        sum = SQL.Expression<Int>(a.fragment)
        sum /= b
        #expect(try sql((sum).fragment) == #"("measure"."a") / ("measure"."b")"#)
        sum = SQL.Expression<Int>(a.fragment)
        sum &= b
        #expect(try sql((sum).fragment) == #"("measure"."a") & ("measure"."b")"#)
        sum = SQL.Expression<Int>(a.fragment)
        sum |= b
        #expect(try sql((sum).fragment) == #"("measure"."a") | ("measure"."b")"#)
        sum = SQL.Expression<Int>(a.fragment)
        sum <<= b
        #expect(try sql((sum).fragment) == #"("measure"."a") << ("measure"."b")"#)
        sum = SQL.Expression<Int>(a.fragment)
        sum >>= b
        #expect(try sql((sum).fragment) == #"("measure"."a") >> ("measure"."b")"#)
        sum = SQL.Expression<Int>(a.fragment)
        sum.negate()
        #expect(try sql((sum).fragment) == #"-("measure"."a")"#)
        var flag = SQL.Expression<Bool>(f.fragment)
        flag.toggle()
        #expect(try sql((flag).fragment) == #"NOT ("measure"."f")"#)
    }
}
