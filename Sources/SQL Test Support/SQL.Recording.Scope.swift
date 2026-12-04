import ISO_9075_Call_Level_Interface
public import SQL
internal import Synchronization

extension SQL.Recording {
    public enum Scope: Hashable, Sendable {
        case read
        case write
        case rollback
    }
}
