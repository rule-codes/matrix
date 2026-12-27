public import Ordinal
public import Vector

public struct Matrix<let Rows: Int, let Columns: Int, Scalar> {
    public var rows: InlineArray<Rows, InlineArray<Columns, Scalar>>

    @inlinable
    public init(rows: consuming InlineArray<Rows, InlineArray<Columns, Scalar>>) {
        self.rows = rows
    }
}

extension Matrix: Swift::Sendable where Scalar: Swift::Sendable {}

extension Matrix where Scalar: Numeric {
    @inlinable
    public func applied(to vector: Vector<Columns, Scalar>) -> Vector<Rows, Scalar> {
        Vector<Rows, Scalar>(
            InlineArray { row in
                var result: Scalar = .zero
                for column in (0..<Columns) { result += rows[row][column] * vector.components[column] }
                return result
            }
        )
    }

    @inlinable
    public func multiplied<let OtherColumns: Int>(
        by other: Matrix<Columns, OtherColumns, Scalar>
    ) -> Matrix<Rows, OtherColumns, Scalar> {
        Matrix<Rows, OtherColumns, Scalar>(
            rows: InlineArray { row in
                InlineArray { column in
                    var result: Scalar = .zero
                    for inner in (0..<Columns) { result += rows[row][inner] * other.rows[inner][column] }
                    return result
                }
            }
        )
    }
}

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
            try InlineArray { column throws(E) in try transform(rows[row][column]) }
        }
        return Matrix<Rows, Columns, Result>(rows: result)
    }
}

extension Matrix {

    @inlinable
    public subscript(row: Ordinal, column: Ordinal) -> Scalar {
        get { rows[unchecked: row][unchecked: column] }
        set { rows[unchecked: row][unchecked: column] = newValue }
    }

    @inlinable
    public var transposed: Matrix<Columns, Rows, Scalar> {
        Matrix<Columns, Rows, Scalar>(
            rows: InlineArray { column in
                InlineArray { row in rows[row][column] }
            }
        )
    }
}

extension Matrix: Swift::AdditiveArithmetic where Scalar: Swift::AdditiveArithmetic {
    @inlinable
    public static var zero: Self { Self(repeating: .zero) }
    @inlinable
    public static func + (lhs: Self, rhs: Self) -> Self {
        Self(rows: InlineArray { row in InlineArray { column in lhs.rows[row][column] + rhs.rows[row][column] } })
    }
    @inlinable
    public static func - (lhs: Self, rhs: Self) -> Self {
        Self(rows: InlineArray { row in InlineArray { column in lhs.rows[row][column] - rhs.rows[row][column] } })
    }
}

extension Matrix: Swift::Equatable where Scalar: Swift::Equatable {
    @inlinable
    public static func == (lhs: Self, rhs: Self) -> Bool {
        (0..<Rows).allSatisfy { row in
            (0..<Columns).allSatisfy { column in lhs.rows[row][column] == rhs.rows[row][column] }
        }
    }
}

extension Matrix: Swift::Hashable where Scalar: Swift::Hashable {
    @inlinable
    public func hash(into hasher: inout Hasher) {
        for row in (0..<Rows) {
            for column in (0..<Columns) { hasher.combine(rows[row][column]) }
        }
    }
}
