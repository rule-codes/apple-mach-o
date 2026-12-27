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
        #expect(relocation.length == 2)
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

extension `Apple.MachO.File Tests`.Test.`Edge Case` {
    @Test
    func `a load command shorter than 8 bytes is refused as truncated`() {
        var bytes = `Apple.MachO.File Tests`.object
        bytes.replaceSubrange(36..<40, with: [4, 0, 0, 0])
        #expect(throws: Apple.MachO.Error.truncated) { try Apple.MachO.File(bytes) }
    }

    @Test
    func `every prefix that cuts a structure short is refused, and none traps`() {
        let object = `Apple.MachO.File Tests`.object
        for count in 0..<256 {
            #expect(throws: Apple.MachO.Error.truncated) { try Apple.MachO.File(Array(object.prefix(count))) }
        }
    }
}

extension `Apple.MachO.File Tests`.Test.Unit {
    @Test
    func `a symbol's section, counted from 1, indexes the sections`() throws {
        let file = try Apple.MachO.File(`Apple.MachO.File Tests`.object)
        let symbol = file.symbols[0]
        #expect(symbol.section == 1)
        #expect(file.sections[Int(symbol.section) - 1].name == "__text")
    }

    @Test
    func `load commands other than LC_SEGMENT_64 and LC_SYMTAB are skipped`() throws {
        var bytes = `Apple.MachO.File Tests`.object
        bytes.replaceSubrange(184..<188, with: [0x26, 0, 0, 0])
        let file = try Apple.MachO.File(bytes)
        #expect(file.sections.map(\.name) == ["__text"])
        #expect(file.symbols.isEmpty)
    }

    @Test
    func `a debugging entry is not a defined symbol`() {
        let entry = Apple.MachO.Symbol(name: "_f", type: 0x2E, section: 1, value: 0)
        #expect(!entry.isDefined)
    }
}

extension `Apple.MachO.File Tests`.Test.`Edge Case` {
    @Test
    func `a load command of 8 bytes, the shortest there is, is accepted`() throws {
        var bytes = `Apple.MachO.File Tests`.object
        bytes.replaceSubrange(184..<192, with: [0x26, 0, 0, 0, 8, 0, 0, 0])
        #expect(try Apple.MachO.File(bytes).sections.map(\.name) == ["__text"])
    }

    @Test
    func `a section that starts at or past the end of the file has no contents`() throws {
        let file = try Apple.MachO.File(`Apple.MachO.File Tests`.object)
        for offset in [UInt32(file.bytes.count), .max] {
            let section = Apple.MachO.Section(name: "", segment: "", address: 0, size: .max, offset: offset, relocations: [])
            #expect(file.contents(of: section).isEmpty)
        }
    }

    @Test(arguments: [152 + 8, 192, 200])
    func `an offset that points past the file is refused where something is read there`(field: Int) {
        var bytes = `Apple.MachO.File Tests`.object
        bytes.replaceSubrange(field..<(field + 4), with: repeatElement(0xFF, count: 4))
        #expect(throws: Apple.MachO.Error.truncated) { try Apple.MachO.File(bytes) }
    }
}
