#if Trigonometry
    public import Angle
    public import Trigonometry

    extension Matrix where Rows == 4, Columns == 4, Scalar: Trigonometry.Circular {

        @inlinable
        public static func rotation(aboutX angle: Angle.Radian.Value<Scalar>) -> Self {
            Self(linear: .rotation(aboutX: angle))
        }

        @inlinable
        public static func rotation(aboutY angle: Angle.Radian.Value<Scalar>) -> Self {
            Self(linear: .rotation(aboutY: angle))
        }

        @inlinable
        public static func rotation(aboutZ angle: Angle.Radian.Value<Scalar>) -> Self {
            Self(linear: .rotation(aboutZ: angle))
        }
    }
#endif
