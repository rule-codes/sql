#if hasFeature(Embedded)
    public typealias _Orderable = _OptionalPromotable
#else
    public typealias _Orderable = Any
#endif
