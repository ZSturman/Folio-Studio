# Unit Tests

- `Dates`: Mostly Nov to Dec 2025, with the suite preserved into the Mar 2026 snapshot
- `Status`: Archived test coverage for the current Folio branch
- `Purpose`: protect the document model, persistence, validation, permissions, and supporting editors from the most obvious regressions

## What This Folder Covers

- Asset thumbnail path handling
- Collection item resource behavior
- SwiftData persistence and integration
- JSON tree rendering behavior
- Permission and bookmark handling
- Launcher and status display behavior
- Validation and deletion edge cases

This suite documents what the current branch considered fragile enough to test directly. It is useful as both quality evidence and as a map of the parts of the app that carried the most complexity.

Return to [../README.md](../README.md).