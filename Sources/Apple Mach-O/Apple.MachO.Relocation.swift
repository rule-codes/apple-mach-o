extension Apple.MachO {
    /// An entry of a section's relocations (`relocation_info`).
    public struct Relocation: Sendable, Hashable {
        /// The offset in the section of the bytes it fixes.
        public let address: UInt32
        /// The symbol table index when `isExternal`, else the section number, counted from 1.
        public let symbol: UInt32
        public let isPCRelative: Bool
        /// The size of the fixed bytes, as a power of two.
        public let length: UInt8
        public let isExternal: Bool
        /// The architecture's relocation type: on arm64 `ARM64_RELOC_BRANCH26` is `Kind.branch26`.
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

extension Apple.MachO.Relocation {
    /// The arm64 relocation types of `<mach-o/arm64/reloc.h>` that name a call's target.
    public enum Kind {
        /// `ARM64_RELOC_BRANCH26`: the target of a `b` or `bl`.
        public static let branch26: UInt8 = 2
    }
}
