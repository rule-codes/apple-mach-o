extension Apple.MachO {
    @frozen public enum Error: Swift.Error, Hashable {
        case truncated
        case magic(UInt32)
    }
}
