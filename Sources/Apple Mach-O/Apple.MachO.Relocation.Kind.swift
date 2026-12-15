extension Apple.MachO.Relocation {
    @frozen public enum Kind {}
}

extension Apple.MachO.Relocation.Kind {
    public static let branch26: UInt8 = 2
    public static let page21: UInt8 = 3
    public static let pageoff12: UInt8 = 4
    public static let gotLoadPage21: UInt8 = 5
    public static let gotLoadPageoff12: UInt8 = 6
}
