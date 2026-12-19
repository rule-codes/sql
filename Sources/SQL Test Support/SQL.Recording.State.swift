public import ISO_9075_Call_Level_Interface
public import SQL
internal import Synchronization

extension SQL.Recording {
    struct State {
        var executed: [ISO.`9075`.Rendering] = []
        var scopes: [Scope] = []
        var results: [[SQL.Row]] = []
        var failures: [ISO.`9075`.Error] = []
    }
}
