public import ISO_9075_Foundation

public struct _RawRepresentableRawRepresentation<QueryOutput: RawRepresentable>:
    SQL.Query.Representable
where QueryOutput.RawValue: SQL.Query.Bindable {
    public var queryOutput: QueryOutput

    public init(queryOutput: QueryOutput) {
        self.queryOutput = queryOutput
    }
}

extension _RawRepresentableRawRepresentation: Equatable where QueryOutput: Equatable {}
extension _RawRepresentableRawRepresentation: Hashable where QueryOutput: Hashable {}
extension _RawRepresentableRawRepresentation: Sendable where QueryOutput: Sendable {}

extension RawRepresentable where RawValue: SQL.Query.Bindable {
    public typealias RawRepresentation = _RawRepresentableRawRepresentation<Self>
}

extension Optional where Wrapped: RawRepresentable, Wrapped.RawValue: SQL.Query.Bindable {
    @_documentation(visibility: private)
    public typealias RawRepresentation = _RawRepresentableRawRepresentation<Wrapped>?
}

extension _RawRepresentableRawRepresentation: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value {
        queryOutput.rawValue.queryBinding
    }
}

extension _RawRepresentableRawRepresentation: SQL.Query.Decodable {
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        let rawValue = try QueryOutput.RawValue(decoder: &decoder)
        guard let queryOutput = QueryOutput(rawValue: rawValue)
        else { throw .dataCorrupted("\(rawValue) as \(QueryOutput.self)") }
        self.init(queryOutput: queryOutput)
    }
}
