# All the Versions of This App I Tried to Build Before I Just Used Notion

For the last few years I kept returning to the same problem in slightly different forms. I wanted one place where my projects, ideas, files, notes, media, references, statuses, and portfolio material could all live together without me having to duplicate the same information across folders, apps, and websites. I built a lot of versions of that idea. Some were broad project-management tools, some were portfolio editors, some were idea triage systems, and some were really just experiments that showed me where the friction was. The short version is that I spent hundreds of hours making different versions of this, and at this point I mostly just use Notion.

This README is my attempt to document that whole arc while I still have the files in one place. I am writing it as a retrospective, not as a product pitch, because what matters to me now is not just what each version did, but what I kept learning, what I kept overbuilding, and why the ending is much simpler than the middle.

## How I Pieced This Together

I wrote this by reading the code, the nested READMEs, the planning notes, the archived experiments, the Git history that still exists inside some subprojects, and the available filesystem timestamps on the surviving files.

That means a few things are solid and a few things are approximate.

- Where a nested Git repo exists, I treat the commit dates as the strongest date evidence.
- Where there is no Git history, I use the earliest and latest surviving file timestamps and I describe them that way instead of pretending they are exact start and end dates.
- In late 2025 especially, several versions overlap, and I suspect I was moving between them rather than finishing one cleanly and then starting the next.
- Some subproject READMEs are boilerplate and do not explain much. In those cases the source code is more revealing than the README.
- I did not find surviving demo GIFs or local video files in this workspace that clearly document these apps, so where visual material mattered I relied on screenshots, wireframes, and setup images that still exist.

## Chronology At A Glance

| Version | Approximate dates | Stack / format | Core idea |
| --- | --- | --- | --- |
| Early wireframes and concept work | Sep 2022 to Sep 2024 | Images, notes, planning docs | A personal system for projects, tasks, notes, attachments, and structured progress |
| Obsidian + Project Management App | Jul 2024 to Sep 2024 | Tauri, React, TypeScript, Python support scripts | A desktop project manager tied to local folders, ideas, snapshots, and Obsidian or VS Code content |
| OPE archive and portfolio-organizer thinking | Sep 2024 to Jan 2026 | Notes, archived Python and Tkinter tooling | `_project.json` as the metadata layer that could organize folders and feed other systems |
| IdeasApp | Sep 2025 to Oct 2025 | SwiftUI, SwiftData, iOS and macOS targets | Narrow the problem to idea capture, triage, prompting, and promotion into project folders |
| Portfolio Organizer (Swift macOS) | Sep 2025 to Dec 2025 | SwiftUI macOS app | Root-folder project management with pre-build JSON generation and a multi-step editor |
| OPE `rpo` | Oct 2025 to Dec 2025 | Next.js, React, TypeScript | A browser-style JSON editor for the same project schema |
| RPOVault | Oct 2025 to Dec 2025 | SwiftUI, SwiftData | A very small experimental branch, closer to a spike than a full product |
| PortfolioEditor | Oct 2025 to Dec 2025 | SwiftUI document app | A simpler JSON document editor with media, references, URLs, and project relations |
| Current Folio | Nov 2025 to Mar 2026 | SwiftUI, SwiftData, FileDocument | The most complete version, built around a custom `.folio` document format |

## 1. Early Wireframes and Concept Work

### What I was trying to solve

Before there was code, there was already a clear pattern in the problem I was trying to solve. I wanted a system that could hold the whole working shape of a project, not just a title and a status. I wanted dates, time spent, progress, tasks, child projects, notes, attachments, and enough structure that I could review work without reopening ten different folders. Even in the earliest material I was not really thinking about a lightweight checklist app. I was already thinking about project context as something that needed its own container.

### What I actually built

At this stage I mostly built visual thinking and planning material rather than software. The earliest surviving visual artifact I found is [`Folio/Versions/OPE/Images/WireframeScreenshot.PNG`](Folio/Versions/OPE/Images/WireframeScreenshot.PNG), which has a filesystem timestamp of September 8, 2022. That image shows a phone and laptop mockup of the same system: a card-based project view with labels, status, due dates, description, progress, tasks, attachments, and a side list of projects. Even that early, the idea was not just "a note about a project." It was "a project as a structured object with many attached parts."

The other image that feels central is [`Folio/Versions/OPE/Images/ToDoWireframe.PNG`](Folio/Versions/OPE/Images/ToDoWireframe.PNG). That one looks like a denser dashboard view with created date, due date, time spent today, lifetime time, a child project area, a progress donut, notes, references, and attachments. It reads like a more information-heavy continuation of the same idea.

There is also [`Folio/Versions/OPE/Images/IMG_6996.PNG`](Folio/Versions/OPE/Images/IMG_6996.PNG), which looks more like a chapter-and-section editor than a project dashboard. I do not want to overstate what that means, but to me it suggests that even early on I was not only thinking about project metadata. I was also thinking about structured editing, nested sections, content modules, and how complex work gets broken into pieces.

The planning notes in [`Folio/Versions/OPE/Notes/Writing.md`](Folio/Versions/OPE/Notes/Writing.md) and [`Folio/Versions/OPE/Notes/Data Structure.md`](Folio/Versions/OPE/Notes/Data%20Structure.md), with surviving timestamps beginning September 15, 2024, push that same idea into words. They describe folder structures for stories, apps, scientific papers, status ladders, and category systems. Even before the later apps existed, the core belief was already there: a project should have structure, and that structure should help both the work itself and the later act of documenting it.

### How it differed from the previous attempt

There was no previous attempt in code yet, but this stage matters because it set the direction for almost everything that came after. The pattern started broad. I was not solving one narrow use case. I was trying to invent a general framework for organizing serious work.

### What seems unfinished or changed direction

What is unfinished here is obvious: these are not products yet. But the more important thing is that the scope was already very wide. The wireframes mix task management, project overviews, attachments, progress tracking, and possibly content editing. That breadth helps explain why the later versions kept splitting into different branches. I was trying to solve several neighboring problems at once before I had decided which one mattered most.

### Date evidence

- Earliest surviving visual artifact I found: September 8, 2022 on [`Folio/Versions/OPE/Images/WireframeScreenshot.PNG`](Folio/Versions/OPE/Images/WireframeScreenshot.PNG)
- Additional surviving OPE notes and planning docs begin on September 15, 2024
- The image folder contains files touched later as well, so I treat the 2022 wireframe as the earliest surviving evidence, not necessarily the only early work

### Representative files

- [`Folio/Versions/OPE/Images/WireframeScreenshot.PNG`](Folio/Versions/OPE/Images/WireframeScreenshot.PNG)
- [`Folio/Versions/OPE/Images/ToDoWireframe.PNG`](Folio/Versions/OPE/Images/ToDoWireframe.PNG)
- [`Folio/Versions/OPE/Images/IMG_6996.PNG`](Folio/Versions/OPE/Images/IMG_6996.PNG)
- [`Folio/Versions/OPE/Notes/Writing.md`](Folio/Versions/OPE/Notes/Writing.md)
- [`Folio/Versions/OPE/Notes/Data Structure.md`](Folio/Versions/OPE/Notes/Data%20Structure.md)

### Text versions of the media

**WireframeScreenshot.PNG, text version:** a device mockup showing the same project view on a phone and a laptop, with a prominent project card, status tags, due date information, description, progress, tasks, and attachments, which tells me I was already thinking about one system that could scale from quick review to fuller desktop editing.

**ToDoWireframe.PNG, text version:** a dense dashboard layout with a title area, created and updated dates, a due-date panel, time tracking, a child-project section, a progress chart, and a lower area for notes, references, images, and attachments, which makes the app feel less like a simple to-do list and more like a control panel for an active project.

## 2. Obsidian + Project Management App

### What I was trying to solve

The first substantial code attempt I found is the Tauri app in [`Folio/Versions/ObsidianAndProjectManagementApp/project-management-app`](Folio/Versions/ObsidianAndProjectManagementApp/project-management-app). By this point I was not just thinking about structure in the abstract. I was trying to make a desktop app that sat close to my real folders, understood projects and ideas, and could bridge the way I worked in code editors and markdown tools.

The Obsidian angle matters here. I was clearly trying to avoid the usual split where project files live in one place, notes live in another, and the tool that claims to organize everything is really just a third place that mirrors both badly.

### What I actually built

This version is a real desktop app scaffold, not just a concept. The nested Git history shows commits on July 20, 21, 23, and 25 of 2024, ending with "Project idea functionality." The source code shows a Tauri + React + TypeScript application with multiple contexts, a custom layout, sidebars, a toolbar, status bar, project lists, idea components, snapshot details, and a new-project wizard.

The README in this folder is basically template text, so the code tells the story better than the README does. In [`src/App.tsx`](Folio/Versions/ObsidianAndProjectManagementApp/project-management-app/src/App.tsx) I found multiple providers wrapped around the app: projects, ideas, UI layout, project output, and an error boundary. In [`src/layoutComponents/AppLayout.tsx`](Folio/Versions/ObsidianAndProjectManagementApp/project-management-app/src/layoutComponents/AppLayout.tsx) and the sidebar components, I found a layout model built around left and right sidebars and configurable UI regions. In [`src/components/NewProjectWizard.tsx`](Folio/Versions/ObsidianAndProjectManagementApp/project-management-app/src/components/NewProjectWizard.tsx) I found a form-driven project creation flow. In [`src/utils/projectCreation.ts`](Folio/Versions/ObsidianAndProjectManagementApp/project-management-app/src/utils/projectCreation.ts) I found the part that makes the real intention obvious: this app asked for a save directory, created a new folder, built project data, wrote snapshots, updated a central JSON file, and invoked Tauri commands to initialize the folder.

The data model was already heading in the direction I kept returning to. [`src/defaults/defaultProject.ts`](Folio/Versions/ObsidianAndProjectManagementApp/project-management-app/src/defaults/defaultProject.ts) defines a project with title, directory path, created and modified dates, type, medium, files, ideas, and metadata. [`src/defaults/defaultProjectIdea.ts`](Folio/Versions/ObsidianAndProjectManagementApp/project-management-app/src/defaults/defaultProjectIdea.ts) does the same for ideas, including tags, priority, status, content, links to files or projects, and timestamps.

The experimental side of this version is preserved in [`Folio/Versions/ObsidianAndProjectManagementApp/connectionTest/main2.py`](Folio/Versions/ObsidianAndProjectManagementApp/connectionTest/main2.py) and [`Folio/Versions/ObsidianAndProjectManagementApp/connectionTest/appDataDir.json`](Folio/Versions/ObsidianAndProjectManagementApp/connectionTest/appDataDir.json). That script walks VS Code and Obsidian directories, generates file metadata, builds a filtered directory tree, exports a markdown representation of it, looks for frontmatter flags in Obsidian files, and syncs TODO or README-like material back into code folders. The archived note in [`Folio/Versions/OPE/Archive/Obsidian Plugin Version/Obsidian Plugin.md`](Folio/Versions/OPE/Archive/Obsidian%20Plugin%20Version/Obsidian%20Plugin.md) makes the same ambition explicit: entry-point markdown files, generated project records, and optional bidirectional updates between the project app and Obsidian.

### How it differed from the previous attempt

This was the point where the idea stopped being just a visual design problem and became a filesystem problem. The early wireframes showed what I wanted the interface to feel like. This version shows that I wanted the app to create directories, write JSON, track snapshots, and pull knowledge in from markdown notes rather than pretending projects lived only inside the app.

### What seems unfinished or changed direction

This version feels ambitious and early at the same time. It has real structure, but it also has the shape of a project that was still deciding what it was. The boilerplate README never got replaced. The Git history is short. The Obsidian connection lives partly in separate test scripts and notes. There are components like [`src/components/UnusedAndToDos.tsx`](Folio/Versions/ObsidianAndProjectManagementApp/project-management-app/src/components/UnusedAndToDos.tsx) that suggest an active but unsettled prototype.

The broader issue is that this app already bundled several hard problems together: project creation, idea capture, UI layout customization, snapshots, file watching, Obsidian integration, and synchronization. That is a lot to stabilize in a first serious implementation.

### Date evidence

- Nested Git repo commits run from July 20, 2024 to July 25, 2024
- The archived Obsidian plugin note has a surviving timestamp of September 15, 2024
- I treat July 2024 as the clearest date range for the app itself, and September 2024 as evidence that the Obsidian-integration thinking continued right after

### Representative files

- [`Folio/Versions/ObsidianAndProjectManagementApp/project-management-app/src/App.tsx`](Folio/Versions/ObsidianAndProjectManagementApp/project-management-app/src/App.tsx)
- [`Folio/Versions/ObsidianAndProjectManagementApp/project-management-app/src/layoutComponents/AppLayout.tsx`](Folio/Versions/ObsidianAndProjectManagementApp/project-management-app/src/layoutComponents/AppLayout.tsx)
- [`Folio/Versions/ObsidianAndProjectManagementApp/project-management-app/src/components/NewProjectWizard.tsx`](Folio/Versions/ObsidianAndProjectManagementApp/project-management-app/src/components/NewProjectWizard.tsx)
- [`Folio/Versions/ObsidianAndProjectManagementApp/project-management-app/src/utils/projectCreation.ts`](Folio/Versions/ObsidianAndProjectManagementApp/project-management-app/src/utils/projectCreation.ts)
- [`Folio/Versions/ObsidianAndProjectManagementApp/connectionTest/main2.py`](Folio/Versions/ObsidianAndProjectManagementApp/connectionTest/main2.py)
- [`Folio/Versions/OPE/Archive/Obsidian Plugin Version/Obsidian Plugin.md`](Folio/Versions/OPE/Archive/Obsidian%20Plugin%20Version/Obsidian%20Plugin.md)

## 3. OPE Archive And Portfolio-Organizer Thinking

### What I was trying to solve

The OPE material is where the general theory becomes much clearer. This is the branch where I can see myself trying to define not just an app, but a system. The question was no longer only "How do I keep track of projects?" It was "How do I give every project folder a reliable schema so other tools can reason about it later?"

That is the part that kept surviving in one form or another. The exact UI changed from version to version, but the `_project.json` idea, or some close relative of it, kept coming back.

### What I actually built

There are three important layers here: prose framing, archived Python tooling, and schema thinking.

The prose framing lives in [`Folio/Versions/OPE/overview.md`](Folio/Versions/OPE/overview.md). That file describes the project as a minimal macOS desktop app for personal use, centered on organization through a generated and configurable JSON schema. It explicitly says the goal is to keep project and idea information in one local place and make it available for other systems to parse later, including a personal portfolio website.

The archived Python tooling lives in [`Folio/Versions/OPE/Archive/Python Version`](Folio/Versions/OPE/Archive/Python%20Version). The clearest file to me is [`OPE.py`](Folio/Versions/OPE/Archive/Python%20Version/OPE.py), which builds a Tkinter app around three verbs: organize, prioritize, and execute. It sets up a root directory, domains, non-project directories, default project JSON generation, summary extraction, thumbnail detection, and aggregate export. [`pre-build.py`](Folio/Versions/OPE/Archive/Python%20Version/pre-build.py) and [`P.py`](Folio/Versions/OPE/Archive/Python%20Version/P.py) expand that system with pre-build JSON generation, prioritization, resource typing, wizard-like flows, and ready-queue export. [`wizard.py`](Folio/Versions/OPE/Archive/Python%20Version/wizard.py) pushes even further into a guided editor model.

The schema thinking shows up all through the notes. [`Folio/Versions/OPE/Notes/Data Structure.md`](Folio/Versions/OPE/Notes/Data%20Structure.md) and [`Folio/Versions/OPE/Notes/Writing.md`](Folio/Versions/OPE/Notes/Writing.md) describe folder patterns, categories, progress ladders, and formats across writing, software, hardware, scientific work, games, and presentations. Looking back, this is where I can see that I was trying to build one system that could organize almost any kind of serious work, not just portfolio projects in the narrow sense.

### How it differed from the previous attempt

Compared with the Obsidian + Project Management App, this was more opinionated about the schema and less dependent on one specific UI shell. The Tauri version still felt like an app that happened to write project data. The OPE material feels like a metadata system first, with interfaces attached to it.

This is also where the personal portfolio connection becomes more explicit. The JSON is not just a local convenience. It is the thing that can later drive views, filters, website content, and review workflows.

### What seems unfinished or changed direction

This part of the archive is messy in a revealing way. It contains multiple overlapping scripts, notes written at different levels of abstraction, and a scope that is probably too broad for one tool. The timeline is also not clean. The surviving notes begin in September 2024, but most of the Python archive files have surviving timestamps from September 2025 through January 2026. So I am treating this as a stream of thinking and prototyping that likely stretched across versions rather than one neatly bounded implementation.

It also seems clear that this branch was trying to solve everything at once: scaffolding, prioritization, resources, categories, exports, and possibly integration with other tools. That breadth explains why later versions narrowed the focus again.

### Date evidence

- [`Folio/Versions/OPE/Notes/*`](Folio/Versions/OPE/Notes) and the Obsidian plugin note have surviving timestamps beginning September 15, 2024
- The archived Python version has surviving file timestamps from September 17, 2025 through January 22, 2026
- Because those dates span a long range, I treat OPE as an ongoing line of thought rather than one short, isolated build

### Representative files

- [`Folio/Versions/OPE/overview.md`](Folio/Versions/OPE/overview.md)
- [`Folio/Versions/OPE/Archive/Python Version/OPE.py`](Folio/Versions/OPE/Archive/Python%20Version/OPE.py)
- [`Folio/Versions/OPE/Archive/Python Version/P.py`](Folio/Versions/OPE/Archive/Python%20Version/P.py)
- [`Folio/Versions/OPE/Archive/Python Version/pre-build.py`](Folio/Versions/OPE/Archive/Python%20Version/pre-build.py)
- [`Folio/Versions/OPE/Archive/Python Version/wizard.py`](Folio/Versions/OPE/Archive/Python%20Version/wizard.py)
- [`Folio/Versions/OPE/Notes/Data Structure.md`](Folio/Versions/OPE/Notes/Data%20Structure.md)

## 4. IdeasApp

### What I was trying to solve

IdeasApp reads to me like a corrective move. Instead of trying to hold the entire lifecycle of a project in one app from the beginning, this branch narrows the problem down to the front of the funnel. The real question here seems to be: how do I capture an idea, triage it seriously, ask the right prompts, and only then promote it into a structured project folder when it is ready?

That is a much more focused question than the broader organizer apps were trying to answer.

### What I actually built

In [`Folio/Versions/IdeasApp/v1/IdeasApp/Shared/Models.swift`](Folio/Versions/IdeasApp/v1/IdeasApp/Shared/Models.swift) I found a surprisingly rich SwiftData model for ideas. An `Idea` has category, content type, potential mediums, stage, status, created and next-review dates, plus linked `Triage`, `Spec`, and `ProjectLink` models. The supported categories span software, hardware, platform, creative, and scientific work. That part matches the broad classification thinking from the OPE notes, but the container is much smaller and more disciplined.

The app has both iOS and macOS targets. On iOS, [`IdeasAppApp.swift`](Folio/Versions/IdeasApp/v1/IdeasApp/IdeasApp/IdeasAppApp.swift) opens into [`InboxView.swift`](Folio/Versions/IdeasApp/v1/IdeasApp/IdeasApp/InboxView.swift), which lists ideas, shows category and content type, and routes into [`TriageAndPromptsView.swift`](Folio/Versions/IdeasApp/v1/IdeasApp/IdeasApp/TriageAndPromptsView.swift). That view calculates a simple priority score from impact, effort, and confidence, and then asks prompts based on the type of idea.

The prompt system in [`Shared/Questions.swift`](Folio/Versions/IdeasApp/v1/IdeasApp/Shared/Questions.swift) is one of the more interesting pieces anywhere in this workspace. It adapts questions based on whether the idea is software, hardware, platform, creative, or scientific, and even refines those prompts based on content type and possible mediums. That tells me this app was not just an inbox. It was trying to become a structured thinking tool.

On macOS, [`IdeasMac/MacInboxView.swift`](Folio/Versions/IdeasApp/v1/IdeasApp/IdeasMac/MacInboxView.swift) goes further by letting ideas be promoted into real folder scaffolds. [`IdeasMac/Scaffold.swift`](Folio/Versions/IdeasApp/v1/IdeasApp/IdeasMac/Scaffold.swift) creates directories, writes `README.md`, `BACKLOG.md`, and domain-specific files like `SPEC.md`, `OUTLINE.md`, `CHARACTERS.md`, or protocol files depending on the idea type.

### How it differed from the previous attempt

This version differs from the OPE line in a way I now find very revealing. Instead of assuming every idea immediately deserves a full project schema, it treats ideas as separate objects that need triage, prompting, and a promotion step. That is a healthier model in some ways. It admits that idea capture and long-term project stewardship are not the same product.

### What seems unfinished or changed direction

This version looks thoughtful, but also short-lived. The surviving timestamps run roughly from September 22, 2025 to October 2, 2025. I did not find a nested Git repo here, so I am relying on the file timestamps. The app also stops just before the harder second half of the problem. It helps shape an idea and scaffold a project folder, but it is not yet the full editor or review system that other branches were trying to become.

That may be exactly why it is useful to look at. It feels like one of the clearest attempts to separate idea development from project maintenance, even if I later moved back toward bigger tools again.

### Date evidence

- Earliest surviving files: September 22, 2025
- Latest surviving files in this branch: October 2, 2025
- No nested Git history found, so I am treating those timestamps as approximate evidence

### Representative files

- [`Folio/Versions/IdeasApp/v1/IdeasApp/Shared/Models.swift`](Folio/Versions/IdeasApp/v1/IdeasApp/Shared/Models.swift)
- [`Folio/Versions/IdeasApp/v1/IdeasApp/Shared/Questions.swift`](Folio/Versions/IdeasApp/v1/IdeasApp/Shared/Questions.swift)
- [`Folio/Versions/IdeasApp/v1/IdeasApp/IdeasApp/InboxView.swift`](Folio/Versions/IdeasApp/v1/IdeasApp/IdeasApp/InboxView.swift)
- [`Folio/Versions/IdeasApp/v1/IdeasApp/IdeasApp/TriageAndPromptsView.swift`](Folio/Versions/IdeasApp/v1/IdeasApp/IdeasApp/TriageAndPromptsView.swift)
- [`Folio/Versions/IdeasApp/v1/IdeasApp/IdeasMac/MacInboxView.swift`](Folio/Versions/IdeasApp/v1/IdeasApp/IdeasMac/MacInboxView.swift)
- [`Folio/Versions/IdeasApp/v1/IdeasApp/IdeasMac/Scaffold.swift`](Folio/Versions/IdeasApp/v1/IdeasApp/IdeasMac/Scaffold.swift)

## 5. Portfolio Organizer (Swift macOS)

### What I was trying to solve

Portfolio Organizer is where I can see myself returning to the larger project-management problem, but with more concrete boundaries than before. The question here was not just how to capture ideas or how to define a schema. It was how to point a Mac app at a real root folder, scan domains and projects, generate missing metadata, and then edit that metadata in place without losing the relationship to the filesystem.

This version feels like a direct attempt to make the folder tree itself the source of truth.

### What I actually built

The app entry point in [`Portfolio_OrganizerApp.swift`](Folio/Versions/OPE/Portfolio%20Organizer/Portfolio%20Organizer/Portfolio_OrganizerApp.swift) opens into [`RootSetupView.swift`](Folio/Versions/OPE/Portfolio%20Organizer/Portfolio%20Organizer/UI/RootSetupView.swift), where the user chooses a root directory, grants bookmark-backed access, and can run a "Pre-Build" step. That pre-build step calls [`ProjectPreBuild.swift`](Folio/Versions/OPE/Portfolio%20Organizer/Portfolio%20Organizer/FS/ProjectPreBuild.swift), which scans `Technology`, `Creative`, and `Expository` domain folders, creates `_project.json` files when missing, assigns IDs, computes recursive timestamps, and handles special folders like `_IDEAS_` and `_COLLECTIONS_`.

The model in [`Model/Project.swift`](Folio/Versions/OPE/Portfolio%20Organizer/Portfolio%20Organizer/Model/Project.swift) is substantial. It includes title, subtitle, summary, visibility, category, mediums, genres, topics, status, tags, resources, thumbnail, created and updated dates, reviewed state, starred, description, story, and follow-up status. That is the clearest continuation of the `_project.json` approach I found in the workspace.

The browsing and editing flow is also fairly developed. [`UI/DomainProjectSplitView.swift`](Folio/Versions/OPE/Portfolio%20Organizer/Portfolio%20Organizer/UI/DomainProjectSplitView.swift) lists domains, projects, and special folders, with filters for follow-up, visibility, featured items, and review state. [`UI/ProjectWizardHost.swift`](Folio/Versions/OPE/Portfolio%20Organizer/Portfolio%20Organizer/UI/ProjectWizardHost.swift) manages dirty state, save behavior, summary validation for public projects, and navigation between project folders. [`UI/ProjectWizard.swift`](Folio/Versions/OPE/Portfolio%20Organizer/Portfolio%20Organizer/UI/ProjectWizard.swift) organizes the editor into sections for general info, classification, thumbnail, resources, collections, and review.

One small but telling detail is in [`Persistence/ProjectStore.swift`](Folio/Versions/OPE/Portfolio%20Organizer/Portfolio%20Organizer/Persistence/ProjectStore.swift): when saving, it deliberately preserves fields like `images`, `planning`, and `collection` from existing JSON. That shows I was already running into the real problem of schema evolution. Once project metadata starts feeding several parts of a workflow, saving one part of it safely becomes a serious concern.

### How it differed from the previous attempt

Compared with IdeasApp, this is much broader and much closer to the full system I had been aiming at from the start. IdeasApp narrowed the problem and added a promotion step. Portfolio Organizer expands again, but with more discipline: rooted folders, generated project files, review flags, and structured editing in place rather than idea triage first.

### What seems unfinished or changed direction

This version looks substantial, but the nested Git history is very short. The local repo shows only two commits on October 1, 2025, even though the surviving files start on September 29, 2025 and extend to December 14, 2025. To me that suggests a real working prototype that either never had its full history preserved here or was developed more loosely than the current Folio app.

It also still depends on a fairly opinionated root-folder structure and pre-build step. That is powerful, but it also asks a lot from the user before the system becomes useful.

### Date evidence

- Earliest surviving files in this branch: September 29, 2025
- Nested Git commits: October 1, 2025
- Latest surviving file activity I found: December 14, 2025
- Because the timestamps extend beyond the tiny Git history, I treat the October 1 repo history as partial rather than complete

### Representative files

- [`Folio/Versions/OPE/Portfolio Organizer/Portfolio Organizer/UI/RootSetupView.swift`](Folio/Versions/OPE/Portfolio%20Organizer/Portfolio%20Organizer/UI/RootSetupView.swift)
- [`Folio/Versions/OPE/Portfolio Organizer/Portfolio Organizer/FS/ProjectPreBuild.swift`](Folio/Versions/OPE/Portfolio%20Organizer/Portfolio%20Organizer/FS/ProjectPreBuild.swift)
- [`Folio/Versions/OPE/Portfolio Organizer/Portfolio Organizer/UI/DomainProjectSplitView.swift`](Folio/Versions/OPE/Portfolio%20Organizer/Portfolio%20Organizer/UI/DomainProjectSplitView.swift)
- [`Folio/Versions/OPE/Portfolio Organizer/Portfolio Organizer/UI/ProjectWizard.swift`](Folio/Versions/OPE/Portfolio%20Organizer/Portfolio%20Organizer/UI/ProjectWizard.swift)
- [`Folio/Versions/OPE/Portfolio Organizer/Portfolio Organizer/Model/Project.swift`](Folio/Versions/OPE/Portfolio%20Organizer/Portfolio%20Organizer/Model/Project.swift)
- [`Folio/Versions/OPE/Portfolio Organizer/Portfolio Organizer/Persistence/ProjectStore.swift`](Folio/Versions/OPE/Portfolio%20Organizer/Portfolio%20Organizer/Persistence/ProjectStore.swift)

## 6. OPE `rpo` (Next.js)

### What I was trying to solve

The `rpo` branch looks like me trying to keep the data model while changing the interface model. Instead of a root-folder-first Mac app with security-scoped bookmarks and pre-build scanning, this version leans into a browser-style editor that can load JSON, edit it, and save it back out.

That makes sense in hindsight. One of the recurring tensions in these projects is that the more tightly the app is coupled to the real filesystem, the more careful and heavy the UX becomes. A web-style JSON editor is a way to keep the schema and loosen the shell.

### What I actually built

This version lives in [`Folio/Versions/OPE/rpo`](Folio/Versions/OPE/rpo). The nested Git history shows an initial Create Next App commit on October 23, 2025 and an "Initial React App" commit on October 26, 2025. The README here is stock Next.js text, so again the code says much more than the README.

[`app/page.tsx`](Folio/Versions/OPE/rpo/app/page.tsx) sets up the main flow: a list of projects, a selected project editor, optional configuration mode, JSON load and save, unsaved-change detection, and reset behavior. [`lib/types.ts`](Folio/Versions/OPE/rpo/lib/types.ts) defines a fairly rich project type with domain, category, mediums, statuses, visibility, images, resources, details, and collection items. [`lib/initial-data.ts`](Folio/Versions/OPE/rpo/lib/initial-data.ts) includes sample projects that look very much like the kind of records the other branches were trying to manage.

[`components/project-editor.tsx`](Folio/Versions/OPE/rpo/components/project-editor.tsx) is the clearest evidence of what this app actually tried to do. It breaks editing into tabs for basic info, tags and classification, content, media, and collection. [`components/configuration-page.tsx`](Folio/Versions/OPE/rpo/components/configuration-page.tsx) adds editable domain, category, status, substatus, and visibility configuration. The existence of files like [`components/image-upload-with-crop.tsx`](Folio/Versions/OPE/rpo/components/image-upload-with-crop.tsx), [`components/editors/resource-editor.tsx`](Folio/Versions/OPE/rpo/components/editors/resource-editor.tsx), and [`components/collection-editor.tsx`](Folio/Versions/OPE/rpo/components/collection-editor.tsx) shows that I was trying to make this more than a raw JSON textarea. I was trying to make a real structured editor in the browser.

### How it differed from the previous attempt

Compared with the Swift Portfolio Organizer, this version shifts the center of gravity from folders to data. The earlier macOS app starts with a root directory and then finds or generates project files. This version starts with JSON, editable options, and import-export. It is the same general schema problem, but with a much lighter operating model.

### What seems unfinished or changed direction

This branch has only a very short Git history and no sign of deeper persistence or integration beyond JSON import and export. It feels like a strong prototype direction more than a finished app. It is also possible that I was using it to test whether the schema itself could survive outside the Mac-native workflow.

The most useful thing about it now is how clearly it shows the schema stabilizing. By this point I knew the kinds of fields I wanted. The question had become how to edit them without paying the full cost of the more complicated desktop versions.

### Date evidence

- Nested Git repo commits on October 23 and October 26, 2025
- Surviving file activity extends through December 29, 2025
- I treat October 2025 as the clearest start and the later timestamps as evidence of continued local changes or revisits

### Representative files

- [`Folio/Versions/OPE/rpo/app/page.tsx`](Folio/Versions/OPE/rpo/app/page.tsx)
- [`Folio/Versions/OPE/rpo/lib/types.ts`](Folio/Versions/OPE/rpo/lib/types.ts)
- [`Folio/Versions/OPE/rpo/lib/initial-data.ts`](Folio/Versions/OPE/rpo/lib/initial-data.ts)
- [`Folio/Versions/OPE/rpo/components/project-editor.tsx`](Folio/Versions/OPE/rpo/components/project-editor.tsx)
- [`Folio/Versions/OPE/rpo/components/configuration-page.tsx`](Folio/Versions/OPE/rpo/components/configuration-page.tsx)
- [`Folio/Versions/OPE/rpo/components/image-upload-with-crop.tsx`](Folio/Versions/OPE/rpo/components/image-upload-with-crop.tsx)

## 7. RPOVault

### What I was trying to solve

This is the hardest branch to interpret with confidence, because there is very little here. My best reading is that `RPOVault` was a lightweight spike, probably to test a small SwiftUI and SwiftData shell under a related name, not a full organizer app in its own right.

### What I actually built

The code in [`RPOVault/RPOVault`](RPOVault/RPOVault) is minimal. [`RPOVaultApp.swift`](RPOVault/RPOVault/RPOVaultApp.swift) sets up a SwiftData container for a single `Item` model. [`ContentView.swift`](RPOVault/RPOVault/ContentView.swift) is essentially the stock add-and-delete list pattern, showing timestamps and basic navigation. There is not enough domain-specific code here for me to call this a real version of the larger system in the same sense as the other branches.

### How it differed from the previous attempt

Compared with `rpo`, this is not a schema editor at all. It looks more like a tiny infrastructure experiment or a placeholder project. That still matters to the overall history, because it shows that not every branch became a full attempt. Some were quick spikes, and this looks like one of them.

### What seems unfinished or changed direction

Almost everything. There is no visible project model beyond a timestamped item, no organizer UI, no metadata schema, and no narrative README. I am including it because it exists in this workspace and because I wanted this document to cover the whole record, but I want to be clear that this is a much smaller branch than the others.

### Date evidence

- Earliest surviving files: October 27, 2025
- Latest surviving file activity: December 29, 2025
- No nested Git history found

### Representative files

- [`RPOVault/RPOVault/RPOVaultApp.swift`](RPOVault/RPOVault/RPOVaultApp.swift)
- [`RPOVault/RPOVault/ContentView.swift`](RPOVault/RPOVault/ContentView.swift)
- [`RPOVault/RPOVault/Item.swift`](RPOVault/RPOVault/Item.swift)

## 8. PortfolioEditor

### What I was trying to solve

PortfolioEditor looks like another important simplification move. Instead of a rooted project manager or a browser-based schema editor, this version focuses on editing a project JSON document directly and keeping the project root close by. It reads like an attempt to make the portfolio record itself easier to work on without carrying the entire organizer system around it.

### What I actually built

This version lives in [`Folio/Versions/PortfolioEditor`](Folio/Versions/PortfolioEditor). [`PortfolioEditorApp.swift`](Folio/Versions/PortfolioEditor/PortfolioEditor/PortfolioEditorApp.swift) uses `DocumentGroup`, which immediately tells me I had shifted into a document-based model again. [`ProjectModel.swift`](Folio/Versions/PortfolioEditor/PortfolioEditor/Models/ProjectModel.swift) defines a relatively compact schema: title, status, created and updated dates, description, tags, images, references, related project IDs, and URLs.

The document layer in [`ProjectDocument.swift`](Folio/Versions/PortfolioEditor/PortfolioEditor/ProjectDocument.swift) is the part that makes the workflow concrete. It reads and writes JSON, keeps track of the file URL, derives the project root from the document location, ensures a `Reference Material` folder exists, can import external items into that reference folder, and can import images into a `media` folder while storing relative paths.

The UI is structured but restrained. [`ContentView.swift`](Folio/Versions/PortfolioEditor/PortfolioEditor/ContentView.swift) uses a navigation view with a sidebar and editor container. [`SidebarView.swift`](Folio/Versions/PortfolioEditor/PortfolioEditor/SidebarView.swift) shows the current project and other open projects. [`OverviewTab.swift`](Folio/Versions/PortfolioEditor/PortfolioEditor/OverviewTab.swift) edits the description. [`MediaTab.swift`](Folio/Versions/PortfolioEditor/PortfolioEditor/MediaTab.swift) supports drag-and-drop media import. [`ReferenceTab.swift`](Folio/Versions/PortfolioEditor/PortfolioEditor/ReferenceTab.swift) manages reference items and tags. [`RelationsTab.swift`](Folio/Versions/PortfolioEditor/PortfolioEditor/RelationsTab.swift) lets one project link to another, either from currently open documents or by reading a JSON file. [`URLsTab.swift`](Folio/Versions/PortfolioEditor/PortfolioEditor/URLsTab.swift) adds basic repo and demo links.

### How it differed from the previous attempt

Compared with `rpo`, PortfolioEditor moves back toward a native document workflow and trims the schema down. Compared with the bigger Swift Portfolio Organizer, it also feels less like a root-folder control panel and more like a focused editor for a single project record at a time. I can see myself trying to make the editing experience more direct and less system-wide.

### What seems unfinished or changed direction

This version has enough parts to be useful, but it also feels like a midpoint rather than an endpoint. The surviving file timestamps run from October 30, 2025 to December 14, 2025, and I did not find separate Git history in this folder. It is more mature than a spike, but less expansive than the current Folio app. I would describe it as a clean, narrower branch that likely fed directly into the thinking behind Folio.

### Date evidence

- Earliest surviving files: October 30, 2025
- Latest surviving file activity: December 14, 2025
- No nested Git history found, so those dates are approximate evidence

### Representative files

- [`Folio/Versions/PortfolioEditor/PortfolioEditor/PortfolioEditorApp.swift`](Folio/Versions/PortfolioEditor/PortfolioEditor/PortfolioEditorApp.swift)
- [`Folio/Versions/PortfolioEditor/PortfolioEditor/ProjectDocument.swift`](Folio/Versions/PortfolioEditor/PortfolioEditor/ProjectDocument.swift)
- [`Folio/Versions/PortfolioEditor/PortfolioEditor/Models/ProjectModel.swift`](Folio/Versions/PortfolioEditor/PortfolioEditor/Models/ProjectModel.swift)
- [`Folio/Versions/PortfolioEditor/PortfolioEditor/MediaTab.swift`](Folio/Versions/PortfolioEditor/PortfolioEditor/MediaTab.swift)
- [`Folio/Versions/PortfolioEditor/PortfolioEditor/ReferenceTab.swift`](Folio/Versions/PortfolioEditor/PortfolioEditor/ReferenceTab.swift)
- [`Folio/Versions/PortfolioEditor/PortfolioEditor/RelationsTab.swift`](Folio/Versions/PortfolioEditor/PortfolioEditor/RelationsTab.swift)

## 9. Current Folio

### What I was trying to solve

Current Folio is the version that feels most like an attempt to gather the strongest parts of the earlier branches into one coherent app. The underlying goal is familiar by now: one place to create and maintain structured project records for portfolio work. But in this version the boundaries are clearer. It is a document-based macOS app for creating `.folio` files, with built-in support for classifications, media, resources, collections, and exportable JSON content.

This is the closest I came, in this workspace at least, to a polished answer.

### What I actually built

The working app lives in [`Folio/Project`](Folio/Project). The nested Git history starts with an initial commit on November 2, 2025, includes a commit labeled "App Store V0.1 push" on November 13, 2025, and continues through December 5, 2025 with changes that simplify image handling. The surviving file activity in the project continues into March 14, 2026, which is the strongest reason I treat this as the latest active version here.

The app entry point in [`FolioApp.swift`](Folio/Project/Folio/FolioApp.swift) uses a launcher window plus a `DocumentGroup` for real document windows. [`LauncherView.swift`](Folio/Project/Folio/UI/LauncherView.swift) manages recent documents, open and new actions, missing-file recovery, and Finder integration. That alone is a step up from the earlier prototypes. It shows attention to the actual lifecycle of using the app, not just editing fields.

The heart of the model is [`FolioDocument.swift`](Folio/Project/Folio/Document/FolioDocument.swift). It defines a rich document with IDs, title, subtitle, summary, public and featured state, domain and category, status and phase, images, assets folder, tags, mediums, genres, topics, subjects, description, story, resources, collections, details, and arbitrary JSON values. It also implements migration from older formats and stores the document as a package with `content.json` plus supporting wrapper data rather than as a single loose JSON file.

The editor shell in [`ContentView.swift`](Folio/Project/Folio/ContentView.swift) is much more developed than the earlier versions. It uses a multi-column `NavigationSplitView`, a secondary sidebar, detailed editing panes, an inspector, a collection view model, image selection, and a collapsible JSON panel. The JSON side of the app is not hidden away. [`JSONDocumentViewer.swift`](Folio/Project/Folio/UI/JSONDocumentViewer.swift) and related tree views make the structured data visible, which feels consistent with how central the schema has always been in these projects.

The persistence and taxonomy layers are also more thought through. [`FolioMigrationPlan.swift`](Folio/Project/Folio/Setup/FolioMigrationPlan.swift) defines the custom document type and schema versioning. [`SeedBootstrapper.swift`](Folio/Project/Folio/Setup/SeedBootstrapper.swift) seeds resource catalogs, project statuses, and domain catalogs into SwiftData. The README in this folder, [`Folio/Project/README.md`](Folio/Project/README.md), describes the app as a structured single source of truth for portfolio project files, which is probably the clearest plain-language summary of the whole line of work.

The testing footprint is also larger here than in earlier versions. I found unit and UI tests for validation, JSON tree rendering, launcher permissions, resources deletion, status display, data persistence, SwiftData behavior, and broader UI flows in [`Folio/Project/UnitTests`](Folio/Project/UnitTests) and [`Folio/Project/UiTests`](Folio/Project/UiTests). That does not make it finished, but it does show a different level of seriousness.

### How it differed from the previous attempt

Compared with PortfolioEditor, current Folio is broader, more polished, and more product-like. Compared with the rooted-folder tools, it moves the center of truth into a custom document format rather than a directory-wide scanning model. Compared with the earliest OPE and PMA versions, it is much more disciplined about what the app is actually for. It is not trying to be everything at once. It is trying to be a portfolio document system.

At the same time, it still carries the older DNA very clearly. The classifications, resources, collections, media handling, JSON visibility, and single-source-of-truth language are all recognizably connected to the older attempts.

### What seems unfinished or changed direction

Even this version still shows active direction changes. The Git history includes UI refinements, validation work, asset-path updates, collection-item path changes, and a later simplification of image uploads that explicitly removes unnecessary image editing functionality. That tells me I was still trimming complexity out of the product while trying to make it more usable.

There is also a separate folder called [`Folio/How to setup adding a video`](Folio/How%20to%20setup%20adding%20a%20video) with screenshots dated December 11, 2025 that document a media workflow for adding a video thumbnail. I read that as evidence that the app was still expanding into richer media handling even while other parts were being simplified.

### Date evidence

- Nested Git history begins November 2, 2025
- "App Store V0.1 push" commit on November 13, 2025
- Additional commits through December 5, 2025
- Surviving file activity in the project extends to March 14, 2026
- Because the Git history is shorter than the later file activity, I treat the repo history as the strongest release-oriented evidence and the later timestamps as evidence of continued local work

### Representative files

- [`Folio/Project/Folio/FolioApp.swift`](Folio/Project/Folio/FolioApp.swift)
- [`Folio/Project/Folio/UI/LauncherView.swift`](Folio/Project/Folio/UI/LauncherView.swift)
- [`Folio/Project/Folio/Document/FolioDocument.swift`](Folio/Project/Folio/Document/FolioDocument.swift)
- [`Folio/Project/Folio/ContentView.swift`](Folio/Project/Folio/ContentView.swift)
- [`Folio/Project/Folio/UI/JSONDocumentViewer.swift`](Folio/Project/Folio/UI/JSONDocumentViewer.swift)
- [`Folio/Project/README.md`](Folio/Project/README.md)
- [`Folio/Project/UnitTests`](Folio/Project/UnitTests)
- [`Folio/Project/UiTests`](Folio/Project/UiTests)

### Text versions of the media

**Current video-thumbnail setup screenshot, text version:** the main editor shows a tall mobile-style preview card with a play button over an image, app branding, a date, and an App Store badge, while the side panel shows a selected thumbnail slot, which makes the media workflow feel closer to preparing a finished promotional asset than just attaching a raw file.

**Current video-thumbnail upload screen, text version:** the editor preview remains on the left while the right panel is focused on a "Video thumbnail" step with a prompt to upload an image that best represents the video, which shows a later-stage concern I did not see in the earlier versions, namely packaging media cleanly for presentation.

## Lessons I Can See More Clearly Now

### I kept trying to solve several products at once

Looking across all of this, the main pattern is not that I kept failing to finish one app. It is that I kept bundling together several adjacent products and then trying to make one system carry all of them. Idea capture, project management, metadata stewardship, folder scaffolding, portfolio editing, media handling, and publication support all matter to me, but they are not the same thing. Each time I treated them as one tool, the complexity returned.

### The schema kept surviving because it was the real idea

The UI changed constantly. The shell changed from wireframes to Tauri, to Python and Tkinter, to SwiftUI, to Next.js, back to SwiftUI document apps. The thing that did not go away was the desire for structured project records. Titles alone were never enough. I kept wanting categories, statuses, resources, collections, timestamps, relationships, and enough consistency that the data could move somewhere else later.

### Filesystem truth is powerful, but it makes the product heavier

Some of the most interesting versions are the ones that work directly with project folders, real file paths, and generated metadata. Those are also the versions that need bookmarks, scanning, migration logic, preservation rules, and careful save behavior. The more truthful the app becomes about the real files, the more demanding it becomes to build and maintain.

### Ideas and projects should probably have stayed separate

IdeasApp is useful to me now because it shows a cleaner division. An idea is not a project record yet. It needs triage, prompting, and maybe a scaffold, but not always a full schema. I think several of these later branches would have been simpler if I had treated idea capture and long-term portfolio documentation as two connected systems instead of one.

### Building the perfect personal system can become its own avoidance loop

This is the hardest lesson to write plainly, but it is the one I trust most now. A lot of this work was real and useful, and I do not want to dismiss it. I learned a great deal about data modeling, document workflows, file access, UI structure, and the shape of my own process. But there is also a point where building the organizer becomes another project that needs organizing. I can see that happening more than once in this archive.

## Where I Landed Now: Notion

The punchline is simple. After all of this, I now just use Notion.

That is not because Notion does everything these apps were trying to do. It does not. It does not give me the exact custom schema I kept chasing. It does not sit as closely on top of my local filesystem as some of the earlier versions wanted to. It does not give me the satisfaction of owning the whole stack.

What it does give me is a place where I can capture ideas, track projects, attach context, add lightweight structure, and keep moving without also taking on the burden of maintaining a custom product. At this point that tradeoff matters more to me than the elegance of a fully bespoke system.

I do not read this workspace as wasted time. I read it as a very detailed record of what I thought the ideal tool needed to do, where the complexity kept entering, and which parts of the problem actually mattered enough to survive each rewrite. If I ever build another version of this, I would start from that lesson rather than from the belief that one app should carry every stage of the work.

For now, the most honest summary is that I spent a long time trying to build the right tool for this, I built a lot of meaningful versions along the way, and the thing I actually use day to day is Notion.

## Appendix: Representative Evidence

This is not an exhaustive list. It is the smaller set of files and media that most clearly support the chronology and claims above.

### Early wireframes and notes

- [`Folio/Versions/OPE/Images/WireframeScreenshot.PNG`](Folio/Versions/OPE/Images/WireframeScreenshot.PNG)
- [`Folio/Versions/OPE/Images/ToDoWireframe.PNG`](Folio/Versions/OPE/Images/ToDoWireframe.PNG)
- [`Folio/Versions/OPE/Images/IMG_6996.PNG`](Folio/Versions/OPE/Images/IMG_6996.PNG)
- [`Folio/Versions/OPE/Notes/Writing.md`](Folio/Versions/OPE/Notes/Writing.md)
- [`Folio/Versions/OPE/Notes/Data Structure.md`](Folio/Versions/OPE/Notes/Data%20Structure.md)

### Obsidian + Project Management App

- [`Folio/Versions/ObsidianAndProjectManagementApp/project-management-app/src/App.tsx`](Folio/Versions/ObsidianAndProjectManagementApp/project-management-app/src/App.tsx)
- [`Folio/Versions/ObsidianAndProjectManagementApp/project-management-app/src/utils/projectCreation.ts`](Folio/Versions/ObsidianAndProjectManagementApp/project-management-app/src/utils/projectCreation.ts)
- [`Folio/Versions/ObsidianAndProjectManagementApp/connectionTest/main2.py`](Folio/Versions/ObsidianAndProjectManagementApp/connectionTest/main2.py)
- [`Folio/Versions/ObsidianAndProjectManagementApp/connectionTest/appDataDir.json`](Folio/Versions/ObsidianAndProjectManagementApp/connectionTest/appDataDir.json)
- [`Folio/Versions/OPE/Archive/Obsidian Plugin Version/Obsidian Plugin.md`](Folio/Versions/OPE/Archive/Obsidian%20Plugin%20Version/Obsidian%20Plugin.md)

### OPE archive and organizer thinking

- [`Folio/Versions/OPE/overview.md`](Folio/Versions/OPE/overview.md)
- [`Folio/Versions/OPE/Archive/Python Version/OPE.py`](Folio/Versions/OPE/Archive/Python%20Version/OPE.py)
- [`Folio/Versions/OPE/Archive/Python Version/P.py`](Folio/Versions/OPE/Archive/Python%20Version/P.py)
- [`Folio/Versions/OPE/Archive/Python Version/wizard.py`](Folio/Versions/OPE/Archive/Python%20Version/wizard.py)

### IdeasApp

- [`Folio/Versions/IdeasApp/v1/IdeasApp/Shared/Models.swift`](Folio/Versions/IdeasApp/v1/IdeasApp/Shared/Models.swift)
- [`Folio/Versions/IdeasApp/v1/IdeasApp/Shared/Questions.swift`](Folio/Versions/IdeasApp/v1/IdeasApp/Shared/Questions.swift)
- [`Folio/Versions/IdeasApp/v1/IdeasApp/IdeasMac/Scaffold.swift`](Folio/Versions/IdeasApp/v1/IdeasApp/IdeasMac/Scaffold.swift)

### Portfolio Organizer

- [`Folio/Versions/OPE/Portfolio Organizer/Portfolio Organizer/FS/ProjectPreBuild.swift`](Folio/Versions/OPE/Portfolio%20Organizer/Portfolio%20Organizer/FS/ProjectPreBuild.swift)
- [`Folio/Versions/OPE/Portfolio Organizer/Portfolio Organizer/UI/DomainProjectSplitView.swift`](Folio/Versions/OPE/Portfolio%20Organizer/Portfolio%20Organizer/UI/DomainProjectSplitView.swift)
- [`Folio/Versions/OPE/Portfolio Organizer/Portfolio Organizer/Model/Project.swift`](Folio/Versions/OPE/Portfolio%20Organizer/Portfolio%20Organizer/Model/Project.swift)

### OPE `rpo`

- [`Folio/Versions/OPE/rpo/app/page.tsx`](Folio/Versions/OPE/rpo/app/page.tsx)
- [`Folio/Versions/OPE/rpo/lib/types.ts`](Folio/Versions/OPE/rpo/lib/types.ts)
- [`Folio/Versions/OPE/rpo/components/project-editor.tsx`](Folio/Versions/OPE/rpo/components/project-editor.tsx)

### RPOVault

- [`RPOVault/RPOVault/ContentView.swift`](RPOVault/RPOVault/ContentView.swift)

### PortfolioEditor

- [`Folio/Versions/PortfolioEditor/PortfolioEditor/ProjectDocument.swift`](Folio/Versions/PortfolioEditor/PortfolioEditor/ProjectDocument.swift)
- [`Folio/Versions/PortfolioEditor/PortfolioEditor/RelationsTab.swift`](Folio/Versions/PortfolioEditor/PortfolioEditor/RelationsTab.swift)

### Current Folio

- [`Folio/Project/Folio/FolioApp.swift`](Folio/Project/Folio/FolioApp.swift)
- [`Folio/Project/Folio/Document/FolioDocument.swift`](Folio/Project/Folio/Document/FolioDocument.swift)
- [`Folio/Project/Folio/ContentView.swift`](Folio/Project/Folio/ContentView.swift)
- [`Folio/Project/Folio/UI/LauncherView.swift`](Folio/Project/Folio/UI/LauncherView.swift)
- [`Folio/Project/README.md`](Folio/Project/README.md)
- [`Folio/How to setup adding a video/Screenshot 2025-12-11 at 14.20.39.png`](Folio/How%20to%20setup%20adding%20a%20video/Screenshot%202025-12-11%20at%2014.20.39.png)
- [`Folio/How to setup adding a video/Screenshot 2025-12-11 at 14.20.47.png`](Folio/How%20to%20setup%20adding%20a%20video/Screenshot%202025-12-11%20at%2014.20.47.png)
