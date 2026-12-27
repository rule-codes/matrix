#if Rotation && Trigonometry
    public import Rotation
    public import Trigonometry

    extension Matrix where Rows == Columns, Scalar: BinaryFloatingPoint & Trigonometry.Circular {

        @inlinable
        public init(_ rotation: Rotation<Rows, Scalar>) {
            self = .identity
            for plane in rotation.planes {
                let angle = plane.angle.underlying
                let (first, second) = (plane.first.underlying, plane.second.underlying)
                if rows.indices.contains(first), rows.indices.contains(second) {
                    turn(first, second, cosine: Scalar.cos(angle), sine: Scalar.sin(angle))
                }
            }
        }
    }
#endif
