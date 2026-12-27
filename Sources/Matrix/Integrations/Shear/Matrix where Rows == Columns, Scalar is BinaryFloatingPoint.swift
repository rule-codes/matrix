#if Shear
    public import Shear

    extension Matrix where Rows == Columns, Scalar: BinaryFloatingPoint {

        @inlinable
        public init(_ shear: Shear<Rows, Scalar>) {
            self = .identity
            let (row, column) = (shear.target.underlying, shear.source.underlying)
            if rows.indices.contains(row), rows.indices.contains(column) { put(shear.factor.value, row, column) }
        }
    }
#endif
