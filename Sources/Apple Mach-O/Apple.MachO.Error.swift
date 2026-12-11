extension Apple.MachO {
    @frozen public enum Error: Swift.Error, Sendable, Hashable {
        case truncated
        case magic(UInt32)
    }
}
