import Product_Macro

extension Apple.MachO {
    @Memberwise
    @frozen public struct Relocation: Hashable {
        public let address: UInt32
        public let symbol: UInt32
        public let isPCRelative: Bool
        public let length: UInt8
        public let isExternal: Bool
        public let type: UInt8
    }
}
