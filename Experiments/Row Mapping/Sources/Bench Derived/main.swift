import Checks
import Derived
import Optic
import Row_Mapping_Sample
import SQL_Mapping

try Sample.timing("derived, body per row", write: { $0.map { Census.Check.Record($0) } }, read: { try $0.map { try $0.value() } })
let mapping = Census.Check.Record.body.partial
try Sample.timing("derived, body once", write: { $0.map { mapping.backward($0) } }, read: { try $0.map { try mapping.forward($0) } })
