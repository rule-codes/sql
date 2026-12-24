public import ISO_9075_2

public struct _RawRepresentableRawRepresentation<QueryOutput: RawRepresentable>:
    SQL.Query.Representable
where QueryOutput.RawValue: SQL.Query.Bindable {
    public var output: QueryOutput

    public init(output: QueryOutput) {
        self.output = output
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
    public var parameter: ISO.`9075`.`2`.Value {
        // swift-linter:disable:next raw value access
        // REASON: this type is the RawRepresentable column representation; binding its raw value is its purpose.
        // swift-linter:disable:next chained rawvalue access
        // REASON: this type is the RawRepresentable column representation; binding its raw value is its purpose.
        output.rawValue.parameter
    }
}

extension _RawRepresentableRawRepresentation: SQL.Query.Decodable {
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        let rawValue = try QueryOutput.RawValue(decoder: &decoder)
        guard let output = QueryOutput(rawValue: rawValue)
        else { throw .dataCorrupted("\(rawValue) as \(QueryOutput.self)") }
        self.init(output: output)
    }
}
