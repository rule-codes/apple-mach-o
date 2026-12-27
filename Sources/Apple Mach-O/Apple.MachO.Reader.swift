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
    func position(_ offset: UInt64) throws(Apple.MachO.Error) -> Int {
        guard let position = Int(exactly: offset), bytes.indices.contains(position) else { throw .truncated }
        return position
    }

    @usableFromInline
    func integer<T: FixedWidthInteger & UnsignedInteger>(_: T.Type, at offset: Int) throws(Apple.MachO.Error) -> T {
        guard let value = bytes.integer(littleEndian: T.self, at: offset) else { throw .truncated }
        return value
    }

    @usableFromInline
    func name(at offset: UInt64) throws(Apple.MachO.Error) -> String {
        let name = bytes.dropFirst(Int(min(offset, UInt64(bytes.count)))).prefix(16)
        guard name.count == 16 else { throw .truncated }
        return String(decoding: name.prefix { $0 != 0 }, as: UTF8.self)
    }

    func string(_ index: UInt32, from start: UInt32) throws(Apple.MachO.Error) -> String {
        guard let text = bytes.string(zeroTerminatedAt: Int(clamping: UInt64(start) &+ UInt64(index))) else { throw .truncated }
        return text
    }
}
