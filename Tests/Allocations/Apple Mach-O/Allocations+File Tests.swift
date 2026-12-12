#if (os(macOS) || os(Linux)) && !DEBUG
    import Apple_Mach_O
    import Benchmark
    import Testing

    extension Allocations {
        static let machO: Apple.MachO.File = {
            var bytes: [UInt8] = []
            func u32(_ value: UInt32) { bytes += (0..<4).map { UInt8(truncatingIfNeeded: value >> (8 * $0)) } }
            func u64(_ value: UInt64) { bytes += (0..<8).map { UInt8(truncatingIfNeeded: value >> (8 * $0)) } }
            func name(_ text: String) { bytes += Array(text.utf8) + [UInt8](repeating: 0, count: 16 - text.utf8.count) }
            let text = 32 + 72 + 80
            for value: UInt32 in [0xFEED_FACF, 0x0100_000C, 0, 1, 1, 72 + 80, 0, 0, 0x19, 72 + 80] { u32(value) }
            name("")
            for value: UInt64 in [0, 8, UInt64(text), 8] { u64(value) }
            for value: UInt32 in [7, 7, 1, 0] { u32(value) }
            name("__text")
            name("__TEXT")
            u64(0)
            u64(8)
            for value: UInt32 in [UInt32(text), 2, 0, 0, 0x8000_0400, 0, 0, 0] { u32(value) }
            u32(0x9400_0000)
            u32(0xD65F_03C0)
            do throws(Apple.MachO.Error) {
                return try Apple.MachO.File(bytes)
            } catch {
                fatalError("\(error)")
            }
        }()

        @Test
        func `File contents of section`() {
            let section = Self.machO.sections[0]
            Self.record("Apple.MachO.File.contents(of:)", expected: 0) {
                Benchmark.consume(Self.machO.contents(of: section))
            }
        }

        @Test
        func `File section in segment`() {
            Self.record("Apple.MachO.File.section(_:in:)", expected: 0) {
                Benchmark.consume(Self.machO.section("__text", in: "__TEXT"))
            }
        }
    }
#endif
