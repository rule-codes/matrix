#if Rotation && Trigonometry
    public import Rotation
    public import Trigonometry

    extension Matrix where Rows == Columns, Scalar: BinaryFloatingPoint & Trigonometry.Circular {

        @inlinable
        public init(_ rotation: Rotation<Rows, Scalar>) {
            self.init(repeating: 0)
            (0..<Rows).forEach { index in rows[index][index] = 1 }
            for plane in rotation.planes {
                let first = plane.first.underlying
                let second = plane.second.underlying
                let sine = Scalar.sin(plane.angle.underlying)
                let cosine = Scalar.cos(plane.angle.underlying)

                (0..<Columns).forEach { column in
                    let a = rows[first][column]
                    let b = rows[second][column]
                    rows[first][column] = cosine * a - sine * b
                    rows[second][column] = sine * a + cosine * b
                }
            }
        }
    }
#endif
