extension Apple.MachO {
    public enum Error: Swift.Error, Sendable, Hashable {
        /// The bytes end before a structure they describe.
        case truncated
        /// The file does not start with the magic number of a 64-bit little-endian Mach-O file.
        case magic(UInt32)
    }
}
