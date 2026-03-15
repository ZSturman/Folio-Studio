# Project Management App

- `Dates`: Jul 2024 by nested Git history, with related concept material continuing into Sep 2024
- `Status`: Abandoned prototype
- `Stack`: Tauri, React, TypeScript
- `Question`: what if a desktop app could create projects, hold ideas, track snapshots, and stay close to the local filesystem instead of hiding behind a web backend?

This folder contains the main desktop implementation of that idea. The application shell already had multiple contexts, sidebars, project creation flows, and a structure that suggests a much larger workspace product was being attempted.

## What To Look At

- `src/App.tsx`: top-level composition and providers.
- `src/layoutComponents/`: workspace-style shell and panel layout.
- `src/components/NewProjectWizard.tsx`: project creation flow.
- `src/utils/projectCreation.ts`: where the filesystem-facing intention becomes concrete.

## Build Expectation

Treat this as a historical prototype. It may still be possible to run with the original toolchain, but the point of keeping it is to preserve the design direction more than to offer a maintained app.

Return to [../README.md](../README.md).
