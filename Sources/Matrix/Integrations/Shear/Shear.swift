#if Shear
    public import Shear

    extension Shear {

        @inlinable
        public var matrix: Matrix<N, N, Scalar> { Matrix(self) }
    }
#endif
