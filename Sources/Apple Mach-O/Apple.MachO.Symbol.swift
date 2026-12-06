extension Apple.MachO {
    /// An entry of the symbol table (`nlist_64`).
    public struct Symbol: Sendable, Hashable {
        public let name: String
        /// `n_type`: the kind bits (`N_TYPE`) and the external bit (`N_EXT`).
        public let type: UInt8
        /// The section the symbol is in, counted from 1; 0 when it is undefined (`NO_SECT`).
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
    /// Defined in a section of this file (`N_SECT`), not a debugging entry (`N_STAB`).
    public var isDefined: Bool { type & 0xE0 == 0 && type & 0x0E == 0x0E }

    /// Visible to other files (`N_EXT`).
    public var isExternal: Bool { type & 0x01 != 0 }
}
