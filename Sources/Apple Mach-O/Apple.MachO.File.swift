extension Apple.MachO {
    /// A 64-bit little-endian Mach-O file (`MH_MAGIC_64`): its CPU, sections and symbols.
    public struct File: Sendable {
        public let bytes: [UInt8]
        /// `cputype`: `0x0100000C` is arm64 (`CPU_TYPE_ARM64`).
        public let cpu: UInt32
        /// `filetype`: 1 is an object file (`MH_OBJECT`).
        public let kind: UInt32
        /// The sections of every segment, in file order; a symbol's `section` counts from 1 into this list.
        public let sections: [Section]
        public let symbols: [Symbol]

        public init(_ bytes: [UInt8]) throws(Error) {
            let reader = Reader(bytes)
            let magic = try reader.integer(UInt32.self, at: 0)
            guard magic == 0xFEED_FACF else { throw .magic(magic) }
            self.bytes = bytes
            self.cpu = try reader.integer(UInt32.self, at: 4)
            self.kind = try reader.integer(UInt32.self, at: 12)
            let count = Int(try reader.integer(UInt32.self, at: 16))
            var sections: [Section] = []
            var symbols: [Symbol] = []
            var command = 32
            for _ in 0..<count {
                let type = try reader.integer(UInt32.self, at: command)
                let size = Int(try reader.integer(UInt32.self, at: command + 4))
                guard size >= 8 else { throw .truncated }
                switch type {
                case 0x19:
                    sections += try Self.sections(of: reader, segment: command)

                case 0x2:
                    symbols = try Self.symbols(of: reader, command: command)

                default:
                    break
                }
                command += size
            }
            self.sections = sections
            self.symbols = symbols
        }
    }
}

extension Apple.MachO.File {
    /// The contents of `section` in the file.
    public func contents(of section: Apple.MachO.Section) -> ArraySlice<UInt8> {
        let start = Int(section.offset)
        let end = min(UInt64(bytes.count), UInt64(start) + min(section.size, UInt64(bytes.count)))
        guard start <= Int(end) else { return [] }
        return bytes[start..<Int(end)]
    }

    /// The section named `name` in segment `segment`, such as `__debug_line` in `__DWARF`.
    public func section(_ name: String, in segment: String) -> Apple.MachO.Section? {
        sections.first { $0.name == name && $0.segment == segment }
    }
}

extension Apple.MachO.File {
    /// The sections of the `LC_SEGMENT_64` command at `segment`.
    private static func sections(of reader: Apple.MachO.Reader, segment: Int) throws(Apple.MachO.Error) -> [Apple.MachO.Section] {
        let count = Int(try reader.integer(UInt32.self, at: segment + 64))
        var sections: [Apple.MachO.Section] = []
        sections.reserveCapacity(min(count, reader.bytes.count / 80))
        for index in 0..<count {
            let at = segment + 72 + index * 80
            let relocationOffset = Int(try reader.integer(UInt32.self, at: at + 56))
            let relocationCount = Int(try reader.integer(UInt32.self, at: at + 60))
            var relocations: [Apple.MachO.Relocation] = []
            relocations.reserveCapacity(min(relocationCount, reader.bytes.count / 8))
            for entry in 0..<relocationCount {
                let base = relocationOffset + entry * 8
                let address = try reader.integer(UInt32.self, at: base)
                let packed = try reader.integer(UInt32.self, at: base + 4)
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
                    name: try reader.name(at: at, width: 16),
                    segment: try reader.name(at: at + 16, width: 16),
                    address: try reader.integer(UInt64.self, at: at + 32),
                    size: try reader.integer(UInt64.self, at: at + 40),
                    offset: try reader.integer(UInt32.self, at: at + 48),
                    relocations: relocations
                )
            )
        }
        return sections
    }

    /// The symbols of the `LC_SYMTAB` command at `command`.
    private static func symbols(of reader: Apple.MachO.Reader, command: Int) throws(Apple.MachO.Error) -> [Apple.MachO.Symbol] {
        let offset = Int(try reader.integer(UInt32.self, at: command + 8))
        let count = Int(try reader.integer(UInt32.self, at: command + 12))
        let strings = Int(try reader.integer(UInt32.self, at: command + 16))
        var symbols: [Apple.MachO.Symbol] = []
        symbols.reserveCapacity(min(count, reader.bytes.count / 16))
        for index in 0..<count {
            let at = offset + index * 16
            let name = Int(try reader.integer(UInt32.self, at: at))
            symbols.append(
                Apple.MachO.Symbol(
                    name: try reader.string(at: strings + name),
                    type: try reader.integer(UInt8.self, at: at + 4),
                    section: try reader.integer(UInt8.self, at: at + 5),
                    value: try reader.integer(UInt64.self, at: at + 8)
                )
            )
        }
        return symbols
    }
}
