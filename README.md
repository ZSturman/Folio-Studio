# Folio Archive

![Folio app icon](Reference/AppIcon/AppIcon.png)

This repository is an archive of related but independent attempts to solve the same personal problem: how to keep projects, ideas, media, metadata, references, and portfolio material in one system without losing the shape of the work.

The important thing to know is that this is not a neat release train. It is closer to a shelf of short stories with a family resemblance. Some branches are polished enough to run. Some are prototypes that taught a single lesson. Some are abandoned sketches that still explain why the later work looks the way it does.

Dates are approximate when they come from filesystem timestamps instead of Git history. The full narrative source is in [docs/HISTORY.md](docs/HISTORY.md).

The current visual identity for the project lives in [Reference/AppIcon/AppIcon.png](Reference/AppIcon/AppIcon.png), which is included here so the repo front page has a clear visual anchor instead of reading like a raw filesystem dump.

## Start Here

| If you want to... | Go here |
| --- | --- |
| Understand the overall arc | [docs/HISTORY.md](docs/HISTORY.md) |
| See the organization system of the repo | [Current/README.md](Current/README.md), [Archive/README.md](Archive/README.md), [Experiments/README.md](Experiments/README.md) |
| Open the most complete app | [Current/FolioStudio/README.md](Current/FolioStudio/README.md) |
| Explore the historical branches | [Archive/README.md](Archive/README.md) |
| Browse supporting assets and legacy workspace material | [Reference/README.md](Reference/README.md) |

## Organization System

Every major branch in this repository follows the same documentation pattern.

- `Dates`: the span of time the branch seems to belong to.
- `Status`: active, archived, prototype, abandoned, spike, or reference-only.
- `Question`: the problem that branch was trying to answer.
- `What survives here`: the code, notes, or assets that still matter.
- `What it led to`: the next branch, if one exists.

At the repo level, the structure is intentionally simple.

- [Current](Current/README.md): the most complete product path.
- [Archive](Archive/README.md): historical versions, concept families, and abandoned attempts.
- [Experiments](Experiments/README.md): side branches and spikes that mattered enough to keep.
- [Reference](Reference/README.md): app icons, setup captures, and legacy workspace material.
- [docs](docs/README.md): long-form narrative and archive notes.

## Map Of The Archive

| Storyline | Dates | Status | What it is | Read more |
| --- | --- | --- | --- | --- |
| Current Folio Studio | Nov 2025 to Mar 2026 | Active snapshot | The clearest, most complete macOS document-based portfolio editor in the archive | [Current/FolioStudio/README.md](Current/FolioStudio/README.md) |
| IdeasApp | Sep 2025 to Oct 2025 | Archived prototype | Idea capture, triage, and project scaffolding separated from long-term project management | [Archive/IdeasApp/README.md](Archive/IdeasApp/README.md) |
| OPE Metadata Systems | Sep 2022 to Jan 2026 | Archived concept family | The broadest thinking branch: wireframes, notes, filesystem-first organizers, and schema experiments | [Archive/OPE-Metadata-Systems/README.md](Archive/OPE-Metadata-Systems/README.md) |
| Obsidian Project Management App | Jul 2024 to Sep 2024 | Abandoned prototype | A Tauri desktop attempt to bridge local projects, ideas, and markdown tools like Obsidian | [Archive/Obsidian-Project-Management-App/README.md](Archive/Obsidian-Project-Management-App/README.md) |
| PortfolioEditor | Oct 2025 to Dec 2025 | Archived prototype | A simpler document-based JSON editor that narrowed the scope before current Folio | [Archive/PortfolioEditor/README.md](Archive/PortfolioEditor/README.md) |
| RPOVault | Oct 2025 to Dec 2025 | Archived spike | A very small SwiftUI and SwiftData experiment kept as context rather than as a product | [Experiments/RPOVault/README.md](Experiments/RPOVault/README.md) |

## How To Read This Repo

If you want the shortest path, start with [Current/FolioStudio/README.md](Current/FolioStudio/README.md) and then jump backward into [Archive/PortfolioEditor/README.md](Archive/PortfolioEditor/README.md) and [Archive/OPE-Metadata-Systems/README.md](Archive/OPE-Metadata-Systems/README.md).

If you want the full story, read [docs/HISTORY.md](docs/HISTORY.md) and then use the README files in each branch as chapter cards for the surviving folders.

If you are here for technical context more than narrative, the most useful branches are current Folio, PortfolioEditor, Portfolio Organizer, and the browser editor in the OPE family.

## License

The original code and documentation in this repository are released under the [MIT License](LICENSE). Third-party material keeps its own terms: npm, Cargo and Swift dependencies listed in the archived projects' lockfiles are installed separately under their own licenses, the default Tauri application icons in `Archive/Obsidian-Project-Management-App` come from the Tauri project template (MIT/Apache-2.0), and Apple product names and badges shown in reference screenshots are trademarks of Apple Inc.
