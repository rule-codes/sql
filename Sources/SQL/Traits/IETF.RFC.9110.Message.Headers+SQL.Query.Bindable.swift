#if IETF_RFC_9110
    public import IETF_RFC_9110
    public import ISO_9075_2

    extension IETF.RFC.`9110`.Message.Headers: SQL.Query.Bindable {
        public var parameter: ISO.`9075`.`2`.Value {
            var lines = ""
            for field in self {
                do throws(IETF.RFC.`9110`.Field.Error) {
                    let checked = try IETF.RFC.`9110`.Field(name: field.name.description, value: field.value.text)
                    if !lines.isEmpty { lines += "\n" }
                    lines += checked.description
                } catch {
                    return .invalid(ISO.`9075`.`2`.Value.Failure("\(field.name) is no header field: \(error)"))
                }
            }
            return .text(lines)
        }
    }

    extension IETF.RFC.`9110`.Message.Headers: SQL.Query.Decodable {
        public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
            var headers = Self()
            for line in try String(decoder: &decoder).split(separator: "\n") {
                guard let colon = line.firstIndex(of: ":") else { throw .dataCorrupted("a line without a colon as a header field") }
                let value = line[line.index(after: colon)...].drop { $0 == " " }
                do throws(IETF.RFC.`9110`.Field.Error) {
                    headers.append(try IETF.RFC.`9110`.Field(name: String(line[..<colon]), value: String(value)))
                } catch {
                    throw .dataCorrupted("\(line[..<colon]) as the name of a header field")
                }
            }
            self = headers
        }
    }

    extension IETF.RFC.`9110`.Message.Headers: SQL.Query.Representable {}
#endif
