#if Rotation && Trigonometry
    public import Rotation
    public import Trigonometry

    extension Rotation where Scalar: Trigonometry.Circular {
        @inlinable
        public var matrix: Matrix<N, N, Scalar> { Matrix(self) }
    }
#endif
