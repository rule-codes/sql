public import ISO_9075_2
public import Time

extension Time.Instant {
    public struct Text: SQL.Query.Representable, Sendable {
        public var output: Time.Instant

        public init(output: Time.Instant) {
            self.output = output
        }
    }
}

extension Time.Instant.Text: SQL.Query.Bindable {
    public var parameter: ISO.`9075`.`2`.Value {
        do throws(ISO.`9075`.`2`.Value.Failure) {
            return .text(try ISO.`9075`.`2`.Literal.timestamp(output))
        } catch {
            return .invalid(error)
        }
    }
}

extension Time.Instant.Text: SQL.Query.Decodable {
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        guard let text = try decoder.decode(String.self) else { throw .missingRequiredColumn }
        do throws(ISO.`9075`.`2`.Value.Failure) {
            self.init(output: try ISO.`9075`.`2`.Literal.instant(text))
        } catch {
            throw .dataCorrupted("\(text) as a timestamp")
        }
    }
}

extension Time.Instant.Text: Swift.Equatable {}
extension Time.Instant.Text: Swift.Hashable {}
