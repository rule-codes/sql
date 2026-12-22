import Checks
import Optic
import SQL_Mapping

extension Census.Repository.ID {
    static var lowercased: Optic<String, String, Self, Self>.Isomorphism.Partial<Never, Never> {
        .init(forward: { .init($0) }, backward: { $0.underlying.lowercased() })
    }
}
