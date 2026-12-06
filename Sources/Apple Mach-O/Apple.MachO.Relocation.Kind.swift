extension Apple.MachO.Relocation {
    /// The arm64 relocation types of `<mach-o/arm64/reloc.h>` that name a call's target.
    public enum Kind {}
}

extension Apple.MachO.Relocation.Kind {
    /// `ARM64_RELOC_BRANCH26`: the target of a `b` or `bl`.
    public static let branch26: UInt8 = 2
}
