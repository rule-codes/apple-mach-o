# apple-mach-o

Not affiliated with or endorsed by Apple.

Reads 64-bit Mach-O files: sections, relocations and symbols, in plain Swift.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/apple-mach-o", branch: "main")`
- `.product(name: "Apple Mach-O", package: "apple-mach-o")`

## Products

- `Apple Mach-O` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Apple_Mach_O

- `Apple.MachO` (enum)
- `Apple.MachO.Error` (enum)
- `Apple.MachO.File` (struct)
- `Apple.MachO.Relocation` (struct)
- `Apple.MachO.Relocation.Kind` (enum)
- `Apple.MachO.Section` (struct)
- `Apple.MachO.Symbol` (struct)
