#if Scale
    public import Scale

    extension Matrix where Rows == Columns, Scalar: AdditiveArithmetic {

        @inlinable
        public init(_ scale: Scale<Rows, Scalar>) {
            self.init(repeating: .zero)
            for index in (0..<Rows) { rows[index][index] = scale.factors[index] }
        }
    }
#endif
