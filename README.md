# apple-mach-o

Use this package when you need to read a 64-bit Mach-O file, the object and executable format of Apple's platforms, and import the `Apple Mach-O` product, whose types live under `Apple.MachO`. `Apple.MachO.File(bytes)` reads the header, the sections of every `LC_SEGMENT_64` command with their relocations, and the symbol table of `LC_SYMTAB`. `file.section("__debug_line", in: "__DWARF")` finds one section and `file.contents(of:)` gives its bytes. The reader is plain Swift over an array of bytes: it builds and runs on Linux too, so a tool can read objects built on a Mac anywhere.

## Laws

- Only 64-bit little-endian files are read: a file that does not start with `0xFEEDFACF` is refused with `Apple.MachO.Error.magic(_:)`, which carries the number it found.
- A structure whose bytes run past the end of the input, or a load command shorter than 8 bytes, is refused with `Apple.MachO.Error.truncated`. No input traps.
- `sections` lists the sections of every segment in file order, so a symbol's `section`, counted from 1, indexes it. Load commands other than `LC_SEGMENT_64` and `LC_SYMTAB` are skipped.
- A relocation keeps every field of `relocation_info`. On arm64 a relocation whose `type` is `Apple.MachO.Relocation.Kind.branch26` names the target of a `b` or `bl`.
- `Symbol.isDefined` is true for a symbol in a section of this file and false for an undefined symbol and a debugging entry; `isExternal` is the `N_EXT` bit.
- `contents(of:)` clips a section that runs past the end of the file to the bytes that are there.
