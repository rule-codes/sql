extension SQL.Observation {
    public struct Wait: Sendable, Hashable {
        public let duration: Duration

        public init(duration: Duration) {
            self.duration = duration
        }
    }
}
