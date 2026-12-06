#if Shear
    public import Shear

    extension Matrix where Rows == Columns, Scalar: BinaryFloatingPoint {

        @inlinable
        public init(_ shear: Shear<Rows, Scalar>) {
            self.init(repeating: 0)
            for index in (0..<Rows) { rows[index][index] = 1 }
            rows[shear.target.underlying][shear.source.underlying] = shear.factor.value
        }
    }
#endif
