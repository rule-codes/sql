import SQL_Test_Support
import Standard_Library_Extensions_Test_Support
import Testing

@Suite(.hang) struct `Laws.Collector Tests` {
    enum Refusal: Swift.Error { case refused }

    @Test func `an attempt gives its value, and a failed attempt is a violation with no value`() async {
        let laws = Laws.Collector()
        #expect(await laws.attempt("a value is read") { () throws(Refusal) in 7 } == 7)
        #expect(await laws.attempt("a value is refused") { () throws(Refusal) -> Swift.Int in throw .refused } == nil)
        #expect(laws.violations.map(\.law) == ["a value is refused"])
    }
}
