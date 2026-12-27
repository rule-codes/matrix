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
            let (one, two) = (Scalar(1), Scalar(2))
            self.init(rows: [
                [one - two * (y * y + z * z), two * (x * y - w * z), two * (x * z + w * y)],
                [two * (x * y + w * z), one - two * (x * x + z * z), two * (y * z - w * x)],
                [two * (x * z - w * y), two * (y * z + w * x), one - two * (x * x + y * y)],
            ])
        }
    }
#endif
