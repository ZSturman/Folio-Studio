# Portfolio Organizer (Swift)

- `Dates`: Sep 2025 to Dec 2025
- `Status`: Archived prototype
- `Stack`: SwiftUI, macOS, filesystem-aware local metadata generation
- `Question`: what if the project organizer should treat the folder tree as the source of truth and generate structured metadata around it?

This branch is one of the most concrete realizations of the OPE worldview. Instead of centering documents, it centers roots, domains, scans, and generated `_project.json` files. It feels like the archive's most determined attempt to build a personal operating layer around local project folders.

## What Lives Here

- `Portfolio Organizer/`: the Swift source for the organizer app.
- `README.md`: this branch guide.

## Why It Was Important

- It preserves the filesystem-first phase of the archive.
- It makes the pre-build metadata idea explicit.
- It shows how much of the project once revolved around domain roots and generated project records.

## Why It Was Left Behind

The branch carries a lot of setup and indexing overhead. Later branches become more document-centered and less interested in treating the whole folder tree as the thing to manage.

## Related Branches

- Concept family: [../README.md](../README.md)
- Browser schema editor companion: [../Browser-Editor-rpo/README.md](../Browser-Editor-rpo/README.md)
- Later document-focused descendant: [../../PortfolioEditor/README.md](../../PortfolioEditor/README.md)
