extension Matrix where Rows == Columns, Scalar: Numeric {

    @inlinable
    public static var identity: Self {
        var result = Self(repeating: .zero)
        for index in result.rows.indices { result.put(1, index, index) }
        return result
    }
}
