public import Finite

public struct Matrix<let Rows: Int, let Columns: Int, Scalar> {
    public var rows: InlineArray<Rows, InlineArray<Columns, Scalar>>

    @inlinable
    public init(rows: consuming InlineArray<Rows, InlineArray<Columns, Scalar>>) {
        self.rows = rows
    }
}

extension Matrix: Swift::Sendable where Scalar: Swift::Sendable {}

extension Matrix {
    @inlinable
    public init(repeating value: Scalar) {
        self.init(rows: InlineArray(repeating: InlineArray(repeating: value)))
    }
}

extension Matrix {

    @inlinable
    public func map<Result, E: Swift::Error>(
        _ transform: (Scalar) throws(E) -> Result
    ) throws(E) -> Matrix<Rows, Columns, Result> {
        let result: InlineArray<Rows, InlineArray<Columns, Result>> = try InlineArray { row throws(E) in
            try InlineArray { column throws(E) in try transform(entry(row, column)) }
        }
        return Matrix<Rows, Columns, Result>(rows: result)
    }
}

extension Matrix {

    @inlinable
    public subscript(row: Finite.Ordinal<Rows>, column: Finite.Ordinal<Columns>) -> Scalar {
        get { rows[row][column] }
        set { rows[row][column] = newValue }
    }

    @inlinable
    @inline(always)
    func entry(_ row: Int, _ column: Int) -> Scalar { rows[row][column] }

    @inlinable
    @inline(always)
    mutating func put(_ entry: Scalar, _ row: Int, _ column: Int) { rows[row][column] = entry }

    @inlinable
    @inline(always)
    func line(_ row: Int) -> InlineArray<Columns, Scalar> { rows[row] }

    @inlinable
    public var transposed: Matrix<Columns, Rows, Scalar> {
        Matrix<Columns, Rows, Scalar>(
            rows: InlineArray { column in
                InlineArray { row in entry(row, column) }
            }
        )
    }
}

extension Matrix: Swift::AdditiveArithmetic where Scalar: Swift::AdditiveArithmetic {
    @inlinable
    public static var zero: Self { Self(repeating: .zero) }
    @inlinable
    public static func + (lhs: Self, rhs: Self) -> Self {
        var result = lhs
        for row in result.rows.indices {
            for column in result.line(row).indices { result.put(lhs.entry(row, column) + rhs.entry(row, column), row, column) }
        }
        return result
    }
    @inlinable
    public static func - (lhs: Self, rhs: Self) -> Self {
        var result = lhs
        for row in result.rows.indices {
            for column in result.line(row).indices { result.put(lhs.entry(row, column) - rhs.entry(row, column), row, column) }
        }
        return result
    }
}

extension Matrix: Swift::Equatable where Scalar: Swift::Equatable {
    @inlinable
    public static func == (lhs: Self, rhs: Self) -> Bool {
        for row in lhs.rows.indices {
            let line = lhs.rows[row]
            for column in line.indices where line[column] != rhs.entry(row, column) { return false }
        }
        return true
    }
}

extension Matrix: Swift::Hashable where Scalar: Swift::Hashable {
    @inlinable
    public func hash(into hasher: inout Hasher) {
        for row in rows.indices {
            let line = rows[row]
            for column in line.indices { hasher.combine(line[column]) }
        }
    }
}
