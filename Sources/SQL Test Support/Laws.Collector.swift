extension Laws {
    public final class Collector {
        public private(set) var violations: [Violation] = []

        public init() {}
    }
}

extension Laws.Collector {
    public func expect<Value: Equatable>(_ law: String, _ actual: Value, _ expected: Value) {
        if actual != expected { record(law, expected: "\(expected)", actual: "\(actual)") }
    }

    @discardableResult
    public func attempt<Value, Failure: Swift.Error>(_ law: String, _ body: () async throws(Failure) -> Value) async -> Value? {
        do throws(Failure) {
            return try await body()
        } catch {
            record(law, expected: "no error", actual: "\(error)")
            return nil
        }
    }

    public func record(_ law: String, expected: String, actual: String) {
        violations.append(Laws.Violation(law: law, expected: expected, actual: actual))
    }
}

extension Laws {
    public static func absent<Failure: Swift.Error>(_ body: () async throws(Failure) -> Void) async -> Bool {
        do throws(Failure) {
            try await body()
            return false
        } catch {
            return true
        }
    }

    public static func refusal<Failure: Swift.Error>(_ body: () async throws(Failure) -> Void) async -> String {
        do throws(Failure) {
            try await body()
            return "no refusal"
        } catch {
            return "\(error)"
        }
    }
}
