extension Apple.MachO {
    /// Little-endian reads at byte offsets of a file, each checked against its end.
    @usableFromInline
    internal struct Reader {
        @usableFromInline let bytes: [UInt8]

        @usableFromInline
        init(_ bytes: [UInt8]) {
            self.bytes = bytes
        }

        @usableFromInline
        func integer<T: FixedWidthInteger & UnsignedInteger>(_: T.Type, at offset: Int) throws(Error) -> T {
            let size = MemoryLayout<T>.size
            guard offset >= 0, offset + size <= bytes.count else { throw .truncated }
            var value: T = 0
            for index in 0..<size {
                value |= T(bytes[offset + index]) << (8 * index)
            }
            return value
        }

        /// A name of a fixed field width, ended by its first zero byte.
        @usableFromInline
        func name(at offset: Int, width: Int) throws(Error) -> String {
            guard offset >= 0, offset + width <= bytes.count else { throw .truncated }
            let field = bytes[offset..<(offset + width)]
            let end = field.firstIndex(of: 0) ?? field.endIndex
            return String(decoding: field[..<end], as: UTF8.self)
        }

        /// A string of a string table, from `offset` to its zero byte.
        @usableFromInline
        func string(at offset: Int) throws(Error) -> String {
            guard offset >= 0, offset < bytes.count else { throw .truncated }
            let end = bytes[offset...].firstIndex(of: 0) ?? bytes.endIndex
            return String(decoding: bytes[offset..<end], as: UTF8.self)
        }
    }
}
