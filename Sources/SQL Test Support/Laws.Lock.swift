import Byte_Test_Support
import IETF_RFC_9562_Test_Support
public import SQL
import Time_Test_Support

extension Laws {
    public enum Lock {}
}

extension Laws.Lock {
    public static func text(of statement: ISO.`9075`.`2`.Rendering) -> String {
        statement.sql + "\n[" + statement.values.map(text(of:)).joined(separator: ", ") + "]"
    }

    public static func text(of value: ISO.`9075`.`2`.Value) -> String {
        switch value {
        case .null: "null"
        case .bool(let bool): bool ? "bool true" : "bool false"
        case .int(let int): "int " + String(int)
        case .double(let double): "double " + String(double.bitPattern)
        case .text(let text): "text " + String(text.utf8.count) + ":" + text
        case .blob(let bytes): "blob " + hex(bytes.map(\.bitPattern))
        case .timestamp(let instant): "timestamp " + String(instant.seconds) + " s " + String(instant.nanoseconds) + " ns"
        case .uuid(let uuid): "uuid " + hex(uuid.byteArray)
        case .decimal(let decimal): "decimal " + String(decimal.utf8.count) + ":" + decimal
        case .json(let bytes): "json " + hex(bytes.map(\.bitPattern))
        case .array(let values, let kind): "array " + text(of: kind) + " [" + values.map(text(of:)).joined(separator: ", ") + "]"
        case .invalid(let failure): "invalid " + String(failure.description.utf8.count) + ":" + failure.description
        }
    }

    static func text(of kind: ISO.`9075`.`2`.Value.Kind) -> String {
        switch kind {
        case .bool: "bool"
        case .int: "int"
        case .double: "double"
        case .text: "text"
        case .blob: "blob"
        case .timestamp: "timestamp"
        case .uuid: "uuid"
        case .decimal: "decimal"
        case .json: "json"
        }
    }

    static func hex(_ bytes: [UInt8]) -> String {
        let digits = Array("0123456789abcdef".utf8)
        var utf8: [UInt8] = []
        utf8.reserveCapacity(bytes.count * 2)
        for byte in bytes {
            utf8.append(digits[Int(byte >> 4)])
            utf8.append(digits[Int(byte & 0x0f)])
        }
        return String(decoding: utf8, as: UTF8.self)
    }
}
