extension Apple.MachO {
    @usableFromInline
    internal struct Reader {
        @usableFromInline let bytes: [UInt8]

        @usableFromInline
        init(_ bytes: [UInt8]) {
            self.bytes = bytes
        }
    }
}

extension Apple.MachO.Reader {
    @usableFromInline
    func integer<T: FixedWidthInteger & UnsignedInteger>(_: T.Type, at offset: Int) throws(Apple.MachO.Error) -> T {
        let size = MemoryLayout<T>.size
        guard offset >= 0, offset + size <= bytes.count else { throw .truncated }
        return bytes[offset..<(offset + size)].reversed().reduce(0) { value, byte in value << 8 | T(byte) }
    }

    @usableFromInline
    func name(at offset: Int, width: Int) throws(Apple.MachO.Error) -> String {
        guard offset >= 0, offset + width <= bytes.count else { throw .truncated }
        let field = bytes[offset..<(offset + width)]
        let end = field.firstIndex(of: 0) ?? field.endIndex
        return String(decoding: field[..<end], as: UTF8.self)
    }

    @usableFromInline
    func string(at offset: Int) throws(Apple.MachO.Error) -> String {
        guard offset >= 0, offset < bytes.count else { throw .truncated }
        let end = bytes[offset...].firstIndex(of: 0) ?? bytes.endIndex
        return String(decoding: bytes[offset..<end], as: UTF8.self)
    }
}
