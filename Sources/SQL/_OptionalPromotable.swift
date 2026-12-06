import Byte
import ISO_9075

public protocol _OptionalPromotable<_Optionalized> {
    associatedtype _Optionalized: _OptionalProtocol = Self?
}
