#if Quaternion
    public import Quaternion

    extension Matrix.Rigid where Scalar: Trigonometry.Circular {

        @inlinable
        public func interpolated(to other: Self, at share: Scalar) -> Self {
            if share == 0 { return self }
            if share == 1 { return other }
            let turn = Quaternion(turn: rotation).interpolated(to: Quaternion(turn: other.rotation), at: share)
            return Self(unchecked: Matrix<3, 3, Scalar>(unit: turn), translation: translation.interpolated(to: other.translation, at: share))
        }
    }
#endif
