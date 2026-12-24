public import ISO_9075_3

extension SQL {
    public protocol Failure: Swift.Error {
        init(_ error: ISO.`9075`.`3`.Error)
    }
}

extension SQL.Failure {
    public init(_ failure: ISO.`9075`.`3`.Failure<Self>) {
        switch failure {
        case .database(let error): self.init(error)
        case .body(let thrown): self = thrown
        }
    }

    public static func database<Value>(_ body: () throws(ISO.`9075`.`3`.Error) -> Value) throws(Self) -> Value {
        do throws(ISO.`9075`.`3`.Error) {
            return try body()
        } catch {
            throw Self(error)
        }
    }
}

extension ISO.`9075`.`3`.Error: SQL.Failure {
    public init(_ error: ISO.`9075`.`3`.Error) {
        self = error
    }
}
