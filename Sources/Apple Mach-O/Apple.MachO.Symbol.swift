extension Apple.MachO {
    @frozen public struct Symbol: Sendable, Hashable {
        public let name: String
        public let type: UInt8
        public let section: UInt8
        public let value: UInt64

        public init(name: String, type: UInt8, section: UInt8, value: UInt64) {
            self.name = name
            self.type = type
            self.section = section
            self.value = value
        }
    }
}

extension Apple.MachO.Symbol {
    public var isDefined: Bool { type & 0xE0 == 0 && type & 0x0E == 0x0E }

    public var isExternal: Bool { type & 0x01 != 0 }
}
