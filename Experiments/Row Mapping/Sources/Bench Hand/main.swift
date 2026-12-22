import Checks
import Hand
import Row_Mapping_Sample
import SQL_Mapping

try Sample.timing("hand", write: { $0.map { Census.Check.Record($0) } }, read: { $0.compactMap { Census.Check($0) } })
