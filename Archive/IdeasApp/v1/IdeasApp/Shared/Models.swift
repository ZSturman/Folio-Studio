//
//  Models.swift
//  IdeasApp
//
//  Created by Zachary Sturman on 9/22/25.
//

import Foundation
import SwiftUI
import SwiftData

@Model
final class Idea {
    enum Category: String, Codable, CaseIterable { case software, hardware, platform, creative, scientific }
    enum Status: String, Codable, CaseIterable { case inbox, triaged, promoted }
    enum Stage: Int16, CaseIterable, Codable {
        case idea=1, brainstorming, outline, drafting, revision, polishing, feedback, finalDraft, launch, done
    }
    enum ContentType: String, Codable, CaseIterable {
        // Creative
        case completedManuscript, fullChapter, draftChapter, detailedOutline, sceneSummary
        case characterProfile, settingDescription, conceptNote, plotPoint, dialogueSnippet
        case brainstormList, nightJotting
        // Software
        case featureList, apiSpec, uiUxMockup, prototype, mvp, module, releaseCandidate, polishedRelease
        // Hardware
        case conceptSketch, productSpec, researchInstrument, consumerReady
        // Games / platform general
        case conceptDoc, gdd, mechanicDemo, tinyJam, shortIndie, fullNarrative, aaaPlan
        // Scientific
        case shortEssay, longArticle, researchPaper, manifestoTheory, bookExplainer
        case theory, experiment, simulation, survey, dataset, reviewPaper
        // Presentations/Lessons
        case shortTalk, lectureDeck, pitchDeck, workshopModule, lessonPlan
    }

    var id: UUID = UUID()
    var title: String = ""
    var notes: String = ""

    var categoryRaw: String = Category.software.rawValue
    var contentTypeRaw: String = ContentType.conceptNote.rawValue
    var potentialMediums: [String] = []

    var stageRaw: Int16 = Stage.idea.rawValue
    var statusRaw: String = Status.inbox.rawValue

    var createdAt: Date = Date()
    var nextReviewAt: Date = Date().addingTimeInterval(7*86400)

    var triage: Triage?
    var spec: Spec?
    var project: ProjectLink?

    init(title: String, category: Category, contentType: ContentType) {
        self.title = title
        self.categoryRaw = category.rawValue
        self.contentTypeRaw = contentType.rawValue
        self.id = UUID()
        self.createdAt = Date()
        self.nextReviewAt = Date().addingTimeInterval(7*86400)
        let triage = Triage()
        let spec = Spec()
        triage.idea = self
        spec.idea = self
        self.triage = triage
        self.spec = spec
    }

    var category: Category {
        get { Category(rawValue: categoryRaw) ?? .software }
        set { categoryRaw = newValue.rawValue }
    }
    var contentType: ContentType {
        get { ContentType(rawValue: contentTypeRaw) ?? .conceptNote }
        set { contentTypeRaw = newValue.rawValue }
    }
    var stage: Stage {
        get { Stage(rawValue: stageRaw) ?? .idea }
        set { stageRaw = newValue.rawValue }
    }
    var status: Status {
        get { Status(rawValue: statusRaw) ?? .inbox }
        set { statusRaw = newValue.rawValue }
    }
}

@Model
final class Triage {
    var impact: Int16 = 2
    var effort: Int16 = 2
    var confidence: Int16 = 2
    var priority: Double = 1.0

    @Relationship(deleteRule: .cascade, inverse: \Idea.triage) var idea: Idea?

    init() {}
}

@Model
final class Spec {
    // Common
    var problem: String = ""
    var user: String = ""
    var whyNow: String = ""
    var outcome: String = ""
    var metric: String = ""
    var risks: String = ""
    var nonGoals: String = ""

    // Software
    var v0Features: String = ""
    var userFlow: String = ""
    var dataModel: String = ""

    // Hardware
    var constraintsHW: String = ""
    var componentsHW: String = ""
    var enclosureHW: String = ""
    var complianceHW: String = ""
    var manufacturabilityHW: String = ""

    // Platform
    var systemDiagram: String = ""
    var interfaces: String = ""
    var updatePlan: String = ""

    // Creative
    var premise: String = ""
    var theme: String = ""
    var genre: String = ""
    var audience: String = ""
    var protagonist: String = ""
    var setting: String = ""
    var antagonist: String = ""
    var hook: String = ""
    var ensemble: String = ""
    var pilot: String = ""
    var logline: String = ""
    var threeAct: String = ""
    var chapterNumber: String = ""
    var sceneGoals: String = ""
    var conflictBeats: String = ""
    var linkPrevNext: String = ""
    var scenePurpose: String = ""
    var locationTime: String = ""
    var reversals: String = ""
    var arc: String = ""
    var relationships: String = ""
    var sensoryDetails: String = ""
    var voices: String = ""
    var sceneHook: String = ""
    var beatType: String = ""
    var stakes: String = ""
    var chapterMap: String = ""
    var polishingNotes: String = ""

    // Scientific
    var researchQuestion: String = ""
    var hypothesis: String = ""
    var domain: String = ""
    var priorWork: String = ""
    var contribution: String = ""
    var assumptions: String = ""
    var predictions: String = ""
    var iv: String = ""
    var dv: String = ""
    var method: String = ""
    var ethics: String = ""
    var population: String = ""
    var sampling: String = ""
    var constructs: String = ""

    @Relationship(deleteRule: .cascade, inverse: \Idea.spec) var idea: Idea?

    init() {}
}

@Model
final class ProjectLink {
    var folderBookmark: Data = Data()
    var entryPath: String = ""
    var statusRaw: String = "scaffolded"
    @Relationship(deleteRule: .nullify, inverse: \Idea.project) var idea: Idea?

    init(folderBookmark: Data, entryPath: String) {
        self.folderBookmark = folderBookmark
        self.entryPath = entryPath
    }
}
