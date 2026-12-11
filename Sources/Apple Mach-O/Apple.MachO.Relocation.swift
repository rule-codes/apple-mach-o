extension Apple.MachO {
    @frozen public struct Relocation: Sendable, Hashable {
        public let address: UInt32
        public let symbol: UInt32
        public let isPCRelative: Bool
        public let length: UInt8
        public let isExternal: Bool
        public let type: UInt8

        public init(address: UInt32, symbol: UInt32, isPCRelative: Bool, length: UInt8, isExternal: Bool, type: UInt8) {
            self.address = address
            self.symbol = symbol
            self.isPCRelative = isPCRelative
            self.length = length
            self.isExternal = isExternal
            self.type = type
        }
    }
}
