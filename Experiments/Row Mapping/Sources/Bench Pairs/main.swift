import Checks
import Pairs
import Row_Mapping_Sample
import SQL_Mapping

try Sample.timing("pairs", write: { try $0.map { try Census.Check.Record($0) } }, read: { try $0.map { try Census.Check($0) } })
