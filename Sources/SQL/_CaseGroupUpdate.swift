import ISO_9075

@dynamicMemberLookup
public struct _CaseGroupUpdate<Payload: SQL.Table> where Payload.QueryOutput: SQL.Table {}

extension _CaseGroupUpdate {
    @available(
        *,
        unavailable,
        message: "Assign the entire case, instead: '$0.enum = .case(value)'"
    )
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Payload.TableColumns, SQL.Columns.Stored<Payload.QueryOutput, Member>
        >
    ) -> any SQL.Query.Expression<Member> {
        get { fatalError("An update only writes this column; it never reads it.") }
        set { _ = newValue }
    }

    @available(
        *,
        unavailable,
        message: "Assign the entire case, instead: '$0.enum = .case(value)'"
    )
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Payload.TableColumns, SQL.Columns.Group<Payload.QueryOutput, Member>
        >
    ) -> _CaseGroupUpdate<Member> {
        get { fatalError("An update only writes this column; it never reads it.") }
        set { _ = newValue }
    }
}
