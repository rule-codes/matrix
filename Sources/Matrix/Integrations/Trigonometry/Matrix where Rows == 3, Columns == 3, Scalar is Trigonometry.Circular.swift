#if Trigonometry
    public import Angle
    public import Trigonometry

    extension Matrix where Rows == 3, Columns == 3, Scalar: Trigonometry.Circular {

        @inlinable
        public static func rotation(aboutX angle: Angle.Radian.Value<Scalar>) -> Self {
            let cosine = Scalar.cos(angle.underlying)
            let sine = Scalar.sin(angle.underlying)
            return Self(rows: [[1, 0, 0], [0, cosine, -sine], [0, sine, cosine]])
        }

        @inlinable
        public static func rotation(aboutY angle: Angle.Radian.Value<Scalar>) -> Self {
            let cosine = Scalar.cos(angle.underlying)
            let sine = Scalar.sin(angle.underlying)
            return Self(rows: [[cosine, 0, sine], [0, 1, 0], [-sine, 0, cosine]])
        }

        @inlinable
        public static func rotation(aboutZ angle: Angle.Radian.Value<Scalar>) -> Self {
            let cosine = Scalar.cos(angle.underlying)
            let sine = Scalar.sin(angle.underlying)
            return Self(rows: [[cosine, -sine, 0], [sine, cosine, 0], [0, 0, 1]])
        }
    }
#endif
