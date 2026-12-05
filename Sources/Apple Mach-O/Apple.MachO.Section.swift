extension Apple.MachO {
    /// A section of a segment (`section_64`), with its relocations.
    public struct Section: Sendable, Hashable {
        public let name: String
        public let segment: String
        public let address: UInt64
        public let size: UInt64
        /// Where its contents start in the file.
        public let offset: UInt32
        public let relocations: [Relocation]

        public init(
            name: String,
            segment: String,
            address: UInt64,
            size: UInt64,
            offset: UInt32,
            relocations: [Relocation]
        ) {
            self.name = name
            self.segment = segment
            self.address = address
            self.size = size
            self.offset = offset
            self.relocations = relocations
        }
    }
}
