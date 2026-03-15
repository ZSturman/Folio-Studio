# Browser Editor (`rpo`)

- `Dates`: Oct 2025 to Dec 2025
- `Status`: Archived prototype
- `Stack`: Next.js, React, TypeScript
- `Question`: what if the schema editor should live in a browser-style interface instead of a desktop app shell?

This branch turns the organizer idea into a JSON-first editor. It is lighter in feel than the Swift organizer, but it is still pursuing the same core belief: the project model should be explicit, inspectable, and editable as structured data.

## What Survives Here

- `app/`: main interface and route structure.
- `components/`: UI pieces for editing the schema and related resources.
- `lib/types.ts`: the clearest quick read if you want to understand the shape of the data model.

## Build Notes

This was a real working prototype, but it is archived here as reference-first. If you want to explore it locally, use the normal Next.js development workflow for the package in this folder.

## Why It Matters

This branch shows that the project briefly flirted with a more web-native editing experience instead of doubling down on macOS-native tooling.

## Related Branches

- Parent family: [../README.md](../README.md)
- Filesystem-first sibling: [../Portfolio-Organizer-Swift/README.md](../Portfolio-Organizer-Swift/README.md)
