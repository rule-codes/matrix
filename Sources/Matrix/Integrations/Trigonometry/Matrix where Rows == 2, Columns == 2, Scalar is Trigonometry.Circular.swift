#if Trigonometry
    public import Angle
    public import Trigonometry

    extension Matrix where Rows == 2, Columns == 2, Scalar: Trigonometry.Circular {

        @inlinable
        public static func rotation(_ angle: Angle.Radian.Value<Scalar>) -> Self {
            let cosine = Scalar.cos(angle.underlying)
            let sine = Scalar.sin(angle.underlying)
            return Self(rows: [[cosine, -sine], [sine, cosine]])
        }
    }
#endif
