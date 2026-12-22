import ISO_9075
import Order
import SQL
import SQL_Macros
import Testing

@Suite struct `SQL.Sorting Tests` {
    @Table("events")
    struct Event: Equatable {
        let id: Int
        let place: String
        let at: Int
    }

    let event = Event(id: 7, place: "a", at: 40)

    @Test func `the primary key ends the order`() {
        let sorting = SQL.Sorting<Event, Int>(.descending) { $0.at }
        #expect(Event.all.sorted(by: sorting).query == Event.all.order { ($0.at.desc(), $0.id.desc()) }.query)
    }

    @Test func `a page starts after the row of its cursor`() {
        let sorting = SQL.Sorting<Event, String, Int> { ($0.place, $0.at) }
        let cursor = sorting.cursor(at: event)
        #expect(cursor == .init("a", 40, primary: 7))
        #expect(cursor != .init("b", 40, primary: 7))
        let expected = Event.where { row in
            SQL.Expression<Bool>("(\(row.place), \(row.at), \(row.id)) > (\("a".parameter), \(40.parameter), \(7.parameter))")
        }
        .order { ($0.place.asc(), $0.at.asc(), $0.id.asc()) }
        #expect(Event.all.sorted(by: sorting, after: cursor).query == expected.query)
    }

    @Test func `no key sorts by the primary key alone`() {
        let sorting = SQL.Sorting<Event> { _ in }
        #expect(Event.all.sorted(by: sorting).query == Event.all.order { $0.id.asc() }.query)
    }
}
