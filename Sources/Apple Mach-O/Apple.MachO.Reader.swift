internal import Standard_Library_Extensions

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
        guard let value = bytes.integer(littleEndian: T.self, at: offset) else { throw .truncated }
        return value
    }

    @usableFromInline
    func name(at offset: Int, width: Int) throws(Apple.MachO.Error) -> String {
        guard offset >= 0, offset + width <= bytes.count else { throw .truncated }
        return String(decoding: bytes[offset..<(offset + width)].prefix { $0 != 0 }, as: UTF8.self)
    }

    @usableFromInline
    func string(at offset: Int) throws(Apple.MachO.Error) -> String {
        guard let text = bytes.string(zeroTerminatedAt: offset) else { throw .truncated }
        return text
    }
}
