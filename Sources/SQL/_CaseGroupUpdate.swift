import ISO_9075_2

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
            Payload.Definition, SQL.Columns.Stored<Payload.QueryOutput, Member>
        >
    ) -> any SQL.Query.Expression<Member> {
        get { Payload.columns[keyPath: keyPath] }
        set { _ = newValue }
    }

    @available(
        *,
        unavailable,
        message: "Assign the entire case, instead: '$0.enum = .case(value)'"
    )
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Payload.Definition, SQL.Columns.Group<Payload.QueryOutput, Member>
        >
    ) -> _CaseGroupUpdate<Member> {
        get { _CaseGroupUpdate<Member>() }
        set { _ = newValue }
    }
}
