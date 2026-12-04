#if Scale
    public import Scale

    extension Matrix where Rows == Columns, Scalar: AdditiveArithmetic {

        @inlinable
        public init(_ scale: Scale<Rows, Scalar>) {
            self.init(repeating: .zero)
            (0..<Rows).forEach { index in rows[index][index] = scale.factors[index] }
        }
    }
#endif
