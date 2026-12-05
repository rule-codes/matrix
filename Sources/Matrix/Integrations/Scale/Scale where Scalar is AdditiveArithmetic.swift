#if Scale
    public import Scale

    extension Scale where Scalar: AdditiveArithmetic {
        @inlinable
        public var matrix: Matrix<N, N, Scalar> { Matrix(self) }
    }
#endif
