//
//  Scaffold.swift
//  IdeasMac
//
//  Created by Zachary Sturman on 9/22/25.
//

import Foundation

enum Scaffold {
    static func make(for idea: Idea, under root: URL) throws -> URL {
        let dir = root.appendingPathComponent("\(slugify(idea.title))-\(yyyymmdd())")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)

        try write(dir/"README.md", readme(idea))
        try write(dir/"BACKLOG.md", "- [ ] Next three steps\n")
        try write(dir/".gitignore", ".DS_Store\n/build\nDerivedData/\n")

        switch idea.category {
        case .software:
            try write(dir/"SPEC.md", """
            ## V0
            \(idea.spec?.v0Features ?? "")

            ## User flow
            \(idea.spec?.userFlow ?? "")

            ## Data model
            \(idea.spec?.dataModel ?? "")
            """)
            try createDirs(dir, ["app","api","docs"])

        case .hardware:
            try createDirs(dir, ["hardware","hardware/electronics","hardware/firmware","hardware/mechanical","hardware/test","hardware/compliance"])
            try write(dir/"hardware/compliance/fcc_ce_ul.md", idea.spec?.complianceHW ?? "")
            try write(dir/"hardware/bom.md", idea.spec?.manufacturabilityHW ?? "")
            try write(dir/"SPEC.md", """
            ## Constraints
            \(idea.spec?.constraintsHW ?? "")

            ## Components
            \(idea.spec?.componentsHW ?? "")

            ## Enclosure
            \(idea.spec?.enclosureHW ?? "")

            ## Prototype & BOM
            \(idea.spec?.manufacturabilityHW ?? "")
            """)

        case .platform:
            try createDirs(dir, ["device","app","cloud","ops","docs"])
            try write(dir/"SPEC.md", """
            ## System diagram
            \(idea.spec?.systemDiagram ?? "")

            ## Interfaces
            \(idea.spec?.interfaces ?? "")

            ## Update plan
            \(idea.spec?.updatePlan ?? "")
            """)

        case .creative:
            try createDirs(dir, ["SCENES","DRAFTS","FINAL","docs"])
            try write(dir/"OUTLINE.md", outlineCreative(idea))
            let protagonist = idea.spec?.protagonist ?? ""
            try write(dir/"CHARACTERS.md", protagonist.isEmpty ? "" : "- \(protagonist)\n")
            try write(dir/"SETTINGS.md", idea.spec?.setting ?? "")
            try routeCreativeArtifacts(idea, at: dir)

        case .scientific:
            try write(dir/"OUTLINE.md", outlineScientific(idea))
            try write(dir/"REFERENCES.md", idea.spec?.priorWork ?? "")
            switch leadMedium(idea) {
            case "Theory":
                try write(dir/"MODEL.md", (idea.spec?.assumptions ?? "") + "\n\n" + (idea.spec?.predictions ?? ""))
                try write(dir/"PREDICTIONS.md", idea.spec?.predictions ?? "")
            case "Experiment":
                try createDirs(dir, ["DATA"])
                try write(dir/"PROTOCOL.md", idea.spec?.method ?? "")
                try write(dir/"ETHICS.md", idea.spec?.ethics ?? "")
                try write(dir/"ANALYSIS.md", "DV(s): \(idea.spec?.dv ?? "")")
            case "Survey":
                try createDirs(dir, ["DATA"])
                try write(dir/"QUESTIONNAIRE.md", idea.spec?.constructs ?? "")
                try write(dir/"SAMPLING.md", idea.spec?.sampling ?? "")
            case "Simulation":
                try createDirs(dir, ["DATA"])
            case "Research Paper", "Review", _:
                break
            }
        }
        return dir
    }

    static func routeCreativeArtifacts(_ idea: Idea, at dir: URL) throws {
        switch idea.contentType {
        case .completedManuscript:
            try write(dir/"FINAL/Manuscript.md", header(idea) + "\n\n" + idea.notes)
        case .fullChapter, .draftChapter:
            let chapterNumber = idea.spec?.chapterNumber ?? ""
            let name = (chapterNumber.isEmpty ? "Chapter" : chapterNumber).replacingOccurrences(of: " ", with: "_")
            try write(dir/"DRAFTS/\(name).md", header(idea))
        case .sceneSummary:
            try write(dir/"SCENES/Scene-\(yyyymmdd()).md", """
            \(header(idea))

            ## Summary
            \(idea.spec?.scenePurpose ?? "")

            ## Location/Time
            \(idea.spec?.locationTime ?? "")

            ## Beats
            \(idea.spec?.reversals ?? "")
            """)
        case .dialogueSnippet:
            try write(dir/"SCENES/Dialogue-\(yyyymmdd()).md", idea.notes)
        default:
            break
        }
    }

    static func readme(_ idea: Idea) -> String {
        """
        # \(idea.title)

        **Category**: \(idea.category.rawValue.capitalized)
        **Content type**: \(idea.contentType.rawValue)
        **Potential mediums**: \(idea.potentialMediums.joined(separator: ", "))

        ## Problem / Premise
        \(((idea.spec?.problem ?? "").isEmpty ? (idea.spec?.premise ?? "") : (idea.spec?.problem ?? "")))

        ## Audience / User
        \(((idea.spec?.user ?? "").isEmpty ? (idea.spec?.audience ?? "") : (idea.spec?.user ?? "")))

        ## Outcome & Metric
        \(idea.spec?.outcome ?? "")
        \(idea.spec?.metric ?? "")

        ## Risks / Non-goals
        \(idea.spec?.risks ?? "")
        \(idea.spec?.nonGoals ?? "")
        """
    }

    static func outlineCreative(_ idea: Idea) -> String {
        """
        ## Premise
        \(idea.spec?.premise ?? "")

        ## Theme
        \(idea.spec?.theme ?? "")

        ## Genre
        \(idea.spec?.genre ?? "")

        ## Logline / Hook
        \(((idea.spec?.logline ?? "").isEmpty ? (idea.spec?.hook ?? "") : (idea.spec?.logline ?? "")))

        ## Three-Act / Season Arc
        \(idea.spec?.threeAct ?? "")

        ## Chapter Map
        \(idea.spec?.chapterMap ?? "")
        """
    }

    static func outlineScientific(_ idea: Idea) -> String {
        """
        ## Research Question
        \(idea.spec?.researchQuestion ?? "")

        ## Hypothesis
        \(idea.spec?.hypothesis ?? "")

        ## Contribution
        \(idea.spec?.contribution ?? "")

        ## Method / Plan
        \(idea.spec?.method ?? "")
        """
    }

    static func header(_ idea: Idea) -> String {
        """
        # \(idea.title)
        _\(idea.contentType.rawValue) • \(yyyymmdd())_
        """
    }

    static func leadMedium(_ idea: Idea) -> String { idea.potentialMediums.first ?? "" }

    static func createDirs(_ base: URL, _ paths: [String]) throws {
        for p in paths { try FileManager.default.createDirectory(at: base.appendingPathComponent(p), withIntermediateDirectories: true) }
    }
    static func write(_ url: URL, _ text: String) throws { try (text.data(using: .utf8)!).write(to: url, options: .atomic) }
}

private extension URL { static func / (lhs: URL, rhs: String) -> URL { lhs.appendingPathComponent(rhs) } }
