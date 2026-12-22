#if Shear
    public import Shear

    extension Matrix where Rows == Columns, Scalar: BinaryFloatingPoint {

        @inlinable
        public init(_ shear: Shear<Rows, Scalar>) {
            self = .identity
            rows[shear.target.underlying][shear.source.underlying] = shear.factor.value
        }
    }
#endif
