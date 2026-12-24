import Byte
import ISO_9075_2

public protocol _OptionalPromotable<_Optionalized> {
    associatedtype _Optionalized: _OptionalProtocol = Self?
}
