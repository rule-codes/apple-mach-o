import Apple_Mach_O
import Testing

enum `Apple.MachO.File Tests` {}

extension `Apple.MachO.File Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `Apple.MachO.File Tests` {
    /// An arm64 object file: one segment with `__text` (8 bytes: `bl _malloc`, `ret`), one relocation, and two
    /// symbols, `_f` defined in section 1 and `_malloc` undefined.
    static var object: [UInt8] {
        var bytes: [UInt8] = []
        func u32(_ value: UInt32) { bytes += (0..<4).map { UInt8(truncatingIfNeeded: value >> (8 * $0)) } }
        func u64(_ value: UInt64) { bytes += (0..<8).map { UInt8(truncatingIfNeeded: value >> (8 * $0)) } }
        func name(_ text: String) {
            let utf8 = Array(text.utf8)
            bytes += utf8 + [UInt8](repeating: 0, count: 16 - utf8.count)
        }
        let commands = 72 + 80 + 24
        let text = 32 + commands
        let relocations = text + 8
        let symbols = relocations + 8
        let strings = symbols + 32
        u32(0xFEED_FACF)
        u32(0x0100_000C)
        u32(0)
        u32(1)
        u32(2)
        u32(UInt32(commands))
        u32(0)
        u32(0)
        u32(0x19)
        u32(72 + 80)
        name("")
        u64(0)
        u64(8)
        u64(UInt64(text))
        u64(8)
        u32(7)
        u32(7)
        u32(1)
        u32(0)
        name("__text")
        name("__TEXT")
        u64(0)
        u64(8)
        u32(UInt32(text))
        u32(2)
        u32(UInt32(relocations))
        u32(1)
        u32(0x8000_0400)
        u32(0)
        u32(0)
        u32(0)
        u32(0x2)
        u32(24)
        u32(UInt32(symbols))
        u32(2)
        u32(UInt32(strings))
        u32(12)
        u32(0x9400_0000)
        u32(0xD65F_03C0)
        u32(0)
        u32(1 | 1 << 24 | 2 << 25 | 1 << 27 | 2 << 28)
        u32(1)
        bytes += [0x0F, 1]
        bytes += [0, 0]
        u64(0)
        u32(4)
        bytes += [0x01, 0]
        bytes += [0, 0]
        u64(0)
        bytes += [0] + Array("_f".utf8) + [0] + Array("_malloc".utf8) + [0]
        return bytes
    }
}

extension `Apple.MachO.File Tests`.Test.Unit {
    @Test
    func `the header, sections, symbols and relocations are read`() throws {
        let file = try Apple.MachO.File(`Apple.MachO.File Tests`.object)
        #expect(file.cpu == 0x0100_000C)
        #expect(file.kind == 1)
        #expect(file.sections.map(\.name) == ["__text"])
        #expect(file.section("__text", in: "__TEXT")?.size == 8)
        #expect(file.symbols.map(\.name) == ["_f", "_malloc"])
        #expect(file.symbols.map(\.isDefined) == [true, false])
        #expect(file.symbols[0].isExternal)
        let relocation = try #require(file.sections.first?.relocations.first)
        #expect(relocation.type == Apple.MachO.Relocation.Kind.branch26)
        #expect(relocation.isExternal)
        #expect(relocation.isPCRelative)
        #expect(relocation.symbol == 1)
        #expect(relocation.address == 0)
        #expect(Array(file.contents(of: file.sections[0])) == [0x00, 0x00, 0x00, 0x94, 0xC0, 0x03, 0x5F, 0xD6])
    }
}

extension `Apple.MachO.File Tests`.Test.`Edge Case` {
    @Test
    func `a file of another format is refused`() {
        #expect(throws: Apple.MachO.Error.magic(0x464C_457F)) {
            try Apple.MachO.File([0x7F, 0x45, 0x4C, 0x46, 2, 1, 1, 0])
        }
    }

    @Test
    func `a file cut short is refused`() {
        #expect(throws: Apple.MachO.Error.truncated) {
            try Apple.MachO.File(Array(`Apple.MachO.File Tests`.object.prefix(40)))
        }
    }
}

extension `Apple.MachO.File Tests`.Test.`Edge Case` {
    @Test
    func `a section larger than the file is clipped to its end`() throws {
        var bytes = `Apple.MachO.File Tests`.object
        bytes.replaceSubrange(144..<152, with: repeatElement(0xFF, count: 8))
        let file = try Apple.MachO.File(bytes)
        #expect(file.sections[0].size == .max)
        #expect(file.contents(of: file.sections[0]).count == bytes.count - 208)
    }

    @Test
    func `a symbol count past the file is refused`() {
        var bytes = `Apple.MachO.File Tests`.object
        bytes.replaceSubrange(196..<200, with: repeatElement(0xFF, count: 4))
        #expect(throws: Apple.MachO.Error.truncated) { try Apple.MachO.File(bytes) }
    }
}
