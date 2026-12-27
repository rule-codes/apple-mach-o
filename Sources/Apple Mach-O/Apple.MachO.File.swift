extension Apple.MachO {
    @frozen public struct File {
        public let bytes: [UInt8]
        public let cpu: UInt32
        public let kind: UInt32
        public let sections: [Section]
        public let symbols: [Symbol]

        public init(_ bytes: [UInt8]) throws(Error) {
            let reader = Reader(bytes)
            let magic = try reader.integer(UInt32.self, at: 0)
            guard magic == 0xFEED_FACF else { throw .magic(magic) }
            self.bytes = bytes
            self.cpu = try reader.integer(UInt32.self, at: 4)
            self.kind = try reader.integer(UInt32.self, at: 12)
            let count = try reader.integer(UInt32.self, at: 16)
            var sections: [Section] = []
            var symbols: [Symbol] = []
            var command: UInt64 = 32
            for _ in 0..<count {
                let at = try reader.position(command)
                let type = try reader.integer(UInt32.self, at: at)
                let size = try reader.integer(UInt32.self, at: at &+ 4)
                guard size >= 8 else { throw .truncated }
                switch type {
                case 0x19:
                    sections += try Self.sections(of: reader, segment: command)

                case 0x2:
                    symbols = try Self.symbols(of: reader, command: command)

                default:
                    break
                }
                command &+= UInt64(size)
            }
            self.sections = sections
            self.symbols = symbols
        }
    }
}

extension Apple.MachO.File {
    public func contents(of section: Apple.MachO.Section) -> ArraySlice<UInt8> {
        let end = UInt64(bytes.count)
        return bytes.dropFirst(Int(min(UInt64(section.offset), end))).prefix(Int(min(section.size, end)))
    }

    public func section(_ name: String, in segment: String) -> Apple.MachO.Section? {
        sections.first { $0.name == name && $0.segment == segment }
    }
}

extension Apple.MachO.File {
    private static func sections(of reader: Apple.MachO.Reader, segment: UInt64) throws(Apple.MachO.Error) -> [Apple.MachO.Section] {
        let count = try reader.integer(UInt32.self, at: reader.position(segment &+ 64))
        var sections: [Apple.MachO.Section] = []
        sections.reserveCapacity(min(Int(clamping: count), reader.bytes.count / 80))
        for index in 0..<count {
            let header = segment &+ 72 &+ UInt64(index) &* 80
            let name = try reader.name(at: header)
            let segmentName = try reader.name(at: header &+ 16)
            let at = try reader.position(header)
            let relocationOffset = UInt64(try reader.integer(UInt32.self, at: at &+ 56))
            let relocationCount = try reader.integer(UInt32.self, at: at &+ 60)
            var relocations: [Apple.MachO.Relocation] = []
            relocations.reserveCapacity(min(Int(clamping: relocationCount), reader.bytes.count / 8))
            for entry in 0..<relocationCount {
                let base = try reader.position(relocationOffset &+ UInt64(entry) &* 8)
                let address = try reader.integer(UInt32.self, at: base)
                let packed = try reader.integer(UInt32.self, at: base &+ 4)
                relocations.append(
                    Apple.MachO.Relocation(
                        address: address,
                        symbol: packed & 0x00FF_FFFF,
                        isPCRelative: packed >> 24 & 1 == 1,
                        length: UInt8(packed >> 25 & 3),
                        isExternal: packed >> 27 & 1 == 1,
                        type: UInt8(packed >> 28 & 0xF)
                    )
                )
            }
            sections.append(
                Apple.MachO.Section(
                    name: name,
                    segment: segmentName,
                    address: try reader.integer(UInt64.self, at: at &+ 32),
                    size: try reader.integer(UInt64.self, at: at &+ 40),
                    offset: try reader.integer(UInt32.self, at: at &+ 48),
                    relocations: relocations
                )
            )
        }
        return sections
    }

    private static func symbols(of reader: Apple.MachO.Reader, command: UInt64) throws(Apple.MachO.Error) -> [Apple.MachO.Symbol] {
        let table = try reader.position(command)
        let offset = UInt64(try reader.integer(UInt32.self, at: table &+ 8))
        let count = try reader.integer(UInt32.self, at: table &+ 12)
        let strings = try reader.integer(UInt32.self, at: table &+ 16)
        var symbols: [Apple.MachO.Symbol] = []
        symbols.reserveCapacity(min(Int(clamping: count), reader.bytes.count / 16))
        for index in 0..<count {
            let at = try reader.position(offset &+ UInt64(index) &* 16)
            let name = try reader.integer(UInt32.self, at: at)
            symbols.append(
                Apple.MachO.Symbol(
                    name: try reader.string(name, from: strings),
                    type: try reader.integer(UInt8.self, at: at &+ 4),
                    section: try reader.integer(UInt8.self, at: at &+ 5),
                    value: try reader.integer(UInt64.self, at: at &+ 8)
                )
            )
        }
        return symbols
    }
}

extension Apple.MachO.File: Swift.Equatable {}
extension Apple.MachO.File: Swift.Hashable {}
