#if Quaternion
    public import Quaternion

    extension Quaternion where Scalar: FloatingPoint {

        @inlinable
        public init?(_ matrix: Matrix<3, 3, Scalar>, within tolerance: Scalar) {
            guard matrix.isRotation(within: tolerance) else { return nil }
            self.init(turn: matrix)
        }

        @inlinable
        init(turn matrix: Matrix<3, 3, Scalar>) {
            let m = matrix
            let trace = m[0, 0] + m[1, 1] + m[2, 2]
            if trace > 0 {
                let s = (trace + Scalar(1)).squareRoot() * Scalar(2)
                self.init(w: s / 4, x: (m[2, 1] - m[1, 2]) / s, y: (m[0, 2] - m[2, 0]) / s, z: (m[1, 0] - m[0, 1]) / s)
            } else if m[0, 0] > m[1, 1], m[0, 0] > m[2, 2] {
                let s = (Scalar(1) + m[0, 0] - m[1, 1] - m[2, 2]).squareRoot() * Scalar(2)
                self.init(w: (m[2, 1] - m[1, 2]) / s, x: s / 4, y: (m[0, 1] + m[1, 0]) / s, z: (m[0, 2] + m[2, 0]) / s)
            } else if m[1, 1] > m[2, 2] {
                let s = (Scalar(1) + m[1, 1] - m[0, 0] - m[2, 2]).squareRoot() * Scalar(2)
                self.init(w: (m[0, 2] - m[2, 0]) / s, x: (m[0, 1] + m[1, 0]) / s, y: s / 4, z: (m[1, 2] + m[2, 1]) / s)
            } else {
                let s = (Scalar(1) + m[2, 2] - m[0, 0] - m[1, 1]).squareRoot() * Scalar(2)
                self.init(w: (m[1, 0] - m[0, 1]) / s, x: (m[0, 2] + m[2, 0]) / s, y: (m[1, 2] + m[2, 1]) / s, z: s / 4)
            }
            if w < 0 { self = -self }
        }

        @inlinable
        public var matrix: Matrix<3, 3, Scalar>? { Matrix(self) }
    }
#endif
