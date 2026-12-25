#if hasFeature(Embedded)
    public typealias _Capturable = SendableMetatype
#else
    public typealias _Capturable = Any
#endif
