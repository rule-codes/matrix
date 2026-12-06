extension Matrix where Rows == Columns, Scalar: Numeric {

    @inlinable
    public static var identity: Self {
        var result = Self(repeating: .zero)
        for index in (0..<Rows) { result.rows[index][index] = 1 }
        return result
    }
}
