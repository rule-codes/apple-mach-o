import Product_Macro

extension Apple.MachO {
    @Memberwise
    @frozen public struct Section: Hashable {
        public let name: String
        public let segment: String
        public let address: UInt64
        public let size: UInt64
        public let offset: UInt32
        public let relocations: [Relocation]
    }
}
