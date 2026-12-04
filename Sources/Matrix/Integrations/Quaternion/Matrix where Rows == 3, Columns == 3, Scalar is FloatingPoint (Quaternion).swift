#if Quaternion
    public import Quaternion

    extension Matrix where Rows == 3, Columns == 3, Scalar: FloatingPoint {

        /// The rotation matrix of a unit quaternion, acting on column vectors.
        ///
        /// The entries are those of the unit formula, so a quaternion that is not of unit length
        /// gives a matrix that is not a rotation; normalise it first.
        @inlinable
        public init(_ quaternion: Quaternion<Scalar>) {
            let (w, x, y, z) = (quaternion.w, quaternion.x, quaternion.y, quaternion.z)
            self.init(rows: [
                [1 - 2 * (y * y + z * z), 2 * (x * y - w * z), 2 * (x * z + w * y)],
                [2 * (x * y + w * z), 1 - 2 * (x * x + z * z), 2 * (y * z - w * x)],
                [2 * (x * z - w * y), 2 * (y * z + w * x), 1 - 2 * (x * x + y * y)],
            ])
        }
    }
#endif
