#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Matrix
    import Projection
    import Shear
    import Testing

    extension Allocations {
        @Test
        func `Matrix counted by hand`() {
            let square = Matrix<2, 2, Swift.Double>(rows: [[2, 1], [1, 3]])
            let other = Matrix<2, 2, Swift.Double>(rows: [[1, 0], [4, 1]])
            let wide = Matrix<2, 3, Swift.Double>(rows: [[1, 2, 3], [4, 5, 6]])
            let affine = Matrix<2, 3, Swift.Double>(linear: square, translation: Vector(x: 1, y: 2))
            let plane = Matrix<3, 3, Swift.Double>(affine)
            let flat = Vector<2, Swift.Double>(x: 1, y: 2)
            let spatial = Vector<3, Swift.Double>(x: 1, y: 2, z: 3)
            let integers = Vector<2, Swift.Int>(x: 1, y: 2)
            Self.record("Matrix.+(_:_:)", expected: 0) { Benchmark.consume(square + other) }
            Self.record("Matrix.-(_:_:)", expected: 0) { Benchmark.consume(square - other) }
            Self.record("Matrix.==(_:_:)", expected: 0) { Benchmark.consume(square == other) }
            Self.record("Matrix.hash(into:)", expected: 0) {
                var hasher = Hasher()
                square.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
            Self.record("Matrix.identity", expected: 0) {
                Benchmark.consume(Matrix<3, 3, Swift.Double>.identity)
                Benchmark.consume(Matrix<2, 3, Swift.Double>.identity)
            }
            Self.record("Matrix.init(_:)", expected: 0) {
                Benchmark.consume(Matrix<3, 3, Swift.Double>(affine))
                Benchmark.consume(Matrix<2, 3, Swift.Double>(plane))
                Benchmark.consume(Matrix<3, 4, Swift.Double>(Matrix<4, 4, Swift.Double>.identity))
            }
            Self.record("Matrix.interpolated(to:at:)", expected: 0) { Benchmark.consume(square.interpolated(to: other, at: 0.5)) }
            Self.record("Matrix.map(_:)", expected: 0) { Benchmark.consume(wide.map { $0 * 2 }) }
            Self.record("Matrix.init(repeating:)", expected: 0) {
                Benchmark.consume(Matrix<3, 4, Swift.Double>(repeating: 1))
            }
            Self.record("Matrix.init(rows:)", expected: 0) {
                Benchmark.consume(Matrix<2, 2, Swift.Double>(rows: [[2, 1], [1, 3]]))
            }
            Self.record("Matrix.subscript(_:_:)", expected: 0) { Benchmark.consume(wide[1, 2]) }
            Self.record("Matrix.transposed", expected: 0) { Benchmark.consume(wide.transposed) }
            Self.record("Matrix.zero", expected: 0) { Benchmark.consume(Matrix<3, 2, Swift.Double>.zero) }
            Self.record("Matrix.applied(to:)", expected: 0) {
                Benchmark.consume(wide.applied(to: spatial))
                Benchmark.consume(affine.applied(to: flat))
                Benchmark.consume(Matrix<2, 3, Swift.Int>.translation(integers).applied(to: integers))
            }
            Self.record("Matrix.multiplied(by: Matrix<Columns, OtherColumns, Scalar>)", expected: 0) {
                Benchmark.consume(square.multiplied(by: wide))
            }
            Self.record("Matrix.multiplied(by:)", expected: 0) { Benchmark.consume(affine.multiplied(by: affine)) }
            Self.record("Matrix.inverted()", expected: 0) {
                do { Benchmark.consume(try square.inverted()) } catch {}
                do { Benchmark.consume(try affine.inverted()) } catch {}
                do { Benchmark.consume(try plane.inverted()) } catch {}
            }
            Self.record("Matrix.singular", expected: 0) { Benchmark.consume(plane.singular) }
            Self.record("Matrix.triangular(adding:)", expected: 0) { Benchmark.consume(plane.triangular(adding: spatial)) }
            Self.record("Matrix.projected(_:)", expected: 0) { Benchmark.consume(plane.projected(flat)) }
            Self.record("Matrix.init(linear:about:)", expected: 0) {
                Benchmark.consume(Matrix<2, 3, Swift.Double>(linear: square, about: flat))
            }
            Self.record("Matrix.scale(_:about:)", expected: 0) {
                Benchmark.consume(Matrix<2, 3, Swift.Double>.scale(flat, about: flat))
                Benchmark.consume(Matrix<2, 3, Swift.Double>.scale(2, about: flat))
            }
            Self.record("Matrix.scale(_:)", expected: 0) {
                Benchmark.consume(Matrix<4, 4, Swift.Double>.scale(spatial))
                Benchmark.consume(Matrix<4, 4, Swift.Double>.scale(2))
            }
            Self.record("Matrix.translation(_:)", expected: 0) {
                Benchmark.consume(Matrix<2, 3, Swift.Double>.translation(flat))
                Benchmark.consume(Matrix<4, 4, Swift.Double>.translation(spatial))
            }
            Self.record("Matrix.looking(at:from:up:)", expected: 0) {
                do {
                    Benchmark.consume(
                        try Matrix<4, 4, Swift.Double>.looking(
                            at: .zero,
                            from: Vector(x: 0, y: 0, z: 5),
                            up: Vector(x: 0, y: 1, z: 0)
                        )
                    )
                } catch {}
            }
        }

        @Test
        func `Matrix fitting counted by hand`() {
            let sources: InlineArray<4, Vector<2, Swift.Double>> = [
                Vector(x: 0, y: 0), Vector(x: 1, y: 0), Vector(x: 1, y: 1), Vector(x: 0, y: 1),
            ]
            let targets: InlineArray<4, Vector<2, Swift.Double>> = [
                Vector(x: 1, y: 1), Vector(x: 3, y: 1), Vector(x: 3, y: 2), Vector(x: 1, y: 3),
            ]
            let three: InlineArray<3, Vector<2, Swift.Double>> = [Vector(x: 0, y: 0), Vector(x: 1, y: 0), Vector(x: 0, y: 1)]
            let moved: InlineArray<3, Vector<2, Swift.Double>> = [Vector(x: 2, y: 1), Vector(x: 3, y: 1), Vector(x: 2, y: 3)]
            Self.record("Matrix.init(fitting: InlineArray<4, Vector<2, Scalar>>, onto: InlineArray<4, Vector<2, Scalar>>)", expected: 0) {
                do { Benchmark.consume(try Matrix<3, 3, Swift.Double>(fitting: sources, onto: targets)) } catch {}
            }
            Self.record("Matrix.init(fitting: InlineArray<Count, Vector<2, Scalar>>, onto: InlineArray<Count, Vector<2, Scalar>>)", expected: 0) {
                do { Benchmark.consume(try Matrix<2, 3, Swift.Double>(fitting: three, onto: moved)) } catch {}
            }
        }

        @Test
        func `Matrix from a shear and a projection counted by hand`() {
            do throws(Shear<2, Swift.Double>.Error) {
                let shear = try Shear<2, Swift.Double>(target: .primary, source: .secondary, factor: 2)
                Self.record("Matrix.init(_: Shear<Rows, Scalar>)", expected: 0) {
                    Benchmark.consume(Matrix<2, 2, Swift.Double>(shear))
                }
                Self.record("Shear.matrix", expected: 0) { Benchmark.consume(shear.matrix) }
            } catch {
                Issue.record(error)
            }
            do throws(Projection<Swift.Double>.Error) {
                let projection = try Projection<Swift.Double>(
                    .orthographic,
                    left: -1,
                    right: 1,
                    bottom: -1,
                    top: 1,
                    near: 1,
                    far: 10,
                    depth: .symmetric
                )
                Self.record("Matrix.init(_: Projection<Scalar>)", expected: 0) {
                    Benchmark.consume(Matrix<4, 4, Swift.Double>(projection))
                }
                Self.record("Projection.matrix", expected: 0) { Benchmark.consume(projection.matrix) }
            } catch {
                Issue.record(error)
            }
        }

        @Test
        func `Matrix.Rigid counted by hand`() {
            let turn = Matrix<3, 3, Swift.Double>(rows: [[0, -1, 0], [1, 0, 0], [0, 0, 1]])
            let offset = Vector<3, Swift.Double>(x: 1, y: 2, z: 3)
            let rigid =
                Matrix<4, 4, Swift.Double>.Rigid(rotation: turn, translation: offset, within: 1e-12)
                ?? .identity
            Self.record("Matrix.Rigid.init(rotation:translation:within:)", expected: 0) {
                Benchmark.consume(Matrix<4, 4, Swift.Double>.Rigid(rotation: turn, translation: offset, within: 1e-12))
            }
            Self.record("Matrix.Rigid.identity", expected: 0) {
                Benchmark.consume(Matrix<4, 4, Swift.Double>.Rigid.identity)
            }
            Self.record("Matrix.Rigid.matrix", expected: 0) { Benchmark.consume(rigid.matrix) }
            Self.record("Matrix.Rigid.applied(to:)", expected: 0) { Benchmark.consume(rigid.applied(to: offset)) }
            Self.record("Matrix.Rigid.inverse", expected: 0) { Benchmark.consume(rigid.inverse) }
            Self.record("Matrix.Rigid.followed(by:)", expected: 0) { Benchmark.consume(rigid.followed(by: rigid)) }
        }
    }
#endif
