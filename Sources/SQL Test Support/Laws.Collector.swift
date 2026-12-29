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
    static func failure<Failure: Swift.Error>(of body: () async throws(Failure) -> Void) async -> Failure? {
        do throws(Failure) {
            try await body()
            return nil
        } catch {
            return error
        }
    }

    public static func absent<Failure: Swift.Error>(_ body: () async throws(Failure) -> Void) async -> Bool {
        await failure(of: body) != nil
    }

    public static func refusal<Failure: Swift.Error>(_ body: () async throws(Failure) -> Void) async -> String {
        await failure(of: body).map { "\($0)" } ?? "no refusal"
    }
}
