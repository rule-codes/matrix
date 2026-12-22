#if Quaternion
    public import Quaternion

    extension Matrix where Rows == 3, Columns == 3, Scalar: FloatingPoint {

        @inlinable
        public init?(_ quaternion: Quaternion<Scalar>) {
            do throws(Vector<4, Scalar>.Error) {
                let unit = try Vector([quaternion.w, quaternion.x, quaternion.y, quaternion.z]).unit.vector
                self.init(unit: Quaternion(w: unit[0], x: unit[1], y: unit[2], z: unit[3]))
            } catch {
                return nil
            }
        }

        @inlinable
        init(unit quaternion: Quaternion<Scalar>) {
            let (w, x, y, z) = (quaternion.w, quaternion.x, quaternion.y, quaternion.z)
            self.init(rows: [
                [1 - 2 * (y * y + z * z), 2 * (x * y - w * z), 2 * (x * z + w * y)],
                [2 * (x * y + w * z), 1 - 2 * (x * x + z * z), 2 * (y * z - w * x)],
                [2 * (x * z - w * y), 2 * (y * z + w * x), 1 - 2 * (x * x + y * y)],
            ])
        }
    }
#endif
