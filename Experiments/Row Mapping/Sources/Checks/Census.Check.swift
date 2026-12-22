public import Time

extension Census {
    public struct Check: Hashable, Sendable {
        public let repository: Census.Repository.ID
        public let head: Git.Commit
        public let kind: Kind
        public let state: State
        public let since: Time.Instant
        public let detail: String
        public let run: String
        public let at: Time.Instant

        public init(
            repository: Census.Repository.ID,
            head: Git.Commit,
            kind: Kind,
            state: State,
            since: Time.Instant? = nil,
            detail: String,
            run: String,
            at: Time.Instant
        ) {
            self.repository = repository
            self.head = head
            self.kind = kind
            self.state = state
            self.since = since ?? at
            self.detail = detail
            self.run = run
            self.at = at
        }
    }
}

extension Census.Check {
    public enum Kind: String, CaseIterable, Hashable, Sendable {
        case linux
        case macos
        case linuxRelease = "linux-release"
        case lint
    }

    public enum State: String, CaseIterable, Hashable, Sendable {
        case green
        case red
        case notrun
    }
}
