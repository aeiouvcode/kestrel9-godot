# KESTREL-9 - recovered Godot 4 source

This directory is the Godot 4 project recovered from the live web build's own pack, not
the original working files. It exists so the game can be opened, edited and rebuilt
instead of living only as a compiled `index.pck`.

## Where it came from

Recovered 2026-12-15 from the published export:

- URL: https://aeiouvcode.github.io/kestrel9-godot/index.pck
- size: 57,440 bytes
- sha256: `3afad5940500442230daf8e930da3e67b77d179a13a3d3902af69970090969ee`
- pack format 2, engine 4.3.0, 15 files
- tool: GDRE Tools v2.7.4 (`gdsdecomp`), full project recovery, 4.3.0 bytecode revision

## What came back

| file | recovered from | size |
| --- | --- | --- |
| `scripts/main.gd` | `res://scripts/main.gdc` (39,077 B) | 39,008 B |
| `scripts/data.gd` | `res://scripts/data.gdc` (7,220 B) | 10,134 B |
| `scripts/enemy.gd` | `res://scripts/enemy.gdc` (3,842 B) | 3,979 B |
| `scripts/audio.gd` | `res://scripts/audio.gdc` (3,621 B) | 3,510 B |
| `scripts/fg.gd` | `res://scripts/fg.gdc` (210 B) | 99 B |
| `scenes/main.tscn` | `.godot/exported/133200997/export-3ad5c15c...-main.scn` | 184 B |
| `project.godot` | `res://project.binary` (730 B) | - |

5 of 5 scripts decompiled, 0 failed. The pack held one scene: a single `Node2D` named
`Main` with `main.gd` attached and no connections, so `scenes/main.tscn` is complete,
not a stub. There are no image or audio assets in the pack; the game draws and
synthesises everything at runtime.

`export_presets.cfg` was **not** in the pack. It was written during the recovery to match
the live build (Web, threads off) so the project can be re-exported as-is.

## Verification

- Godot 4.3.stable opens the project (headless editor and import): no errors, no missing files.
- Recompiling the recovered scripts and decompiling them again yields text identical to
  the recovered `.gd`, 5 of 5 - the round trip is stable.
- A web export from this source produces `index.pck` at 57,440 B, the same size as the
  live pack, with `index.js`, `index.wasm` and the icon PNGs byte-identical to the live
  export. Only the bytecode differs, by a few bytes per script (decompiled source is not
  byte-identical to the original source, though it recompiles to the same behaviour).
- The recovered scene, converted back to text, is identical to the scene in the live pack.
- A rendered frame at 390x780 shows the KESTREL-9 main menu (Campaign / Holdout / Armory / Options).

## Known gaps

- Decompiled output has no comments and not the original formatting. Logic, identifiers,
  string constants and scene structure are as shipped.
- The original `export_presets.cfg`, the editor's `.godot/` cache and any unshipped
  working files are not recoverable from a pack.

## Rebuild

Godot 4.3.stable, open `project.godot`, export preset `Web` (thread support off).
