//
//  Questions.swift
//  IdeasApp
//
//  Created by Zachary Sturman on 9/22/25.
//

import Foundation
import Foundation

struct Question: Identifiable, Hashable {
    let id = UUID()
    let key: WritableKeyPath<Spec, String>
    let prompt: String
    static func text(_ key: WritableKeyPath<Spec, String>, _ prompt: String) -> Question {
        .init(key: key, prompt: prompt)
    }
}

enum MediumLibrary {
    static let byCategory: [Idea.Category:[String]] = [
        .software: ["iOS","Android","Web","Desktop","API","CLI"],
        .hardware: ["Firmware","Embedded Linux","Electronics","Mechanical","Wearable","IoT"],
        .platform: ["Device","App","Cloud","API","OTA"],
        .creative: ["Novel","Short Story","Screenplay","TV Series","Podcast","Comic"],
        .scientific: ["Theory","Experiment","Simulation","Survey","Research Paper","Dataset","Review"]
    ]
}

func baseCommon(_ idea: Idea) -> [Question] {
    [
        .text(\.problem, "Problem to solve?"),
        .text(\.user, "Primary user or audience?"),
        .text(\.whyNow, "Why now?"),
        .text(\.outcome, "Desired outcome?"),
        .text(\.metric, "Success metric?"),
        .text(\.risks, "Top risks?"),
        .text(\.nonGoals, "Non-goals?")
    ]
}

func questions(for idea: Idea) -> [Question] {
    var q = baseCommon(idea)
    switch idea.category {
    case .software:
        q += [.text(\.v0Features,"V0 in one week?"), .text(\.userFlow,"Main user flow?"), .text(\.dataModel,"Data model sketch?")]
    case .hardware:
        q += [
            .text(\.constraintsHW,"Constraints: size/power/cost/env?"),
            .text(\.componentsHW,"MCU/sensors/radios/power?"),
            .text(\.enclosureHW,"Enclosure & durability?"),
            .text(\.complianceHW,"Compliance needs (FCC/CE/UL/RoHS)?"),
            .text(\.manufacturabilityHW,"Prototype path and BOM ceiling?")
        ]
    case .platform:
        q += [.text(\.systemDiagram,"System blocks and links?"), .text(\.interfaces,"Interfaces device↔app↔cloud?"), .text(\.updatePlan,"Updates/OTA/versioning?")]
    case .creative:
        q += creativePrompts(idea.contentType)
    case .scientific:
        q += [
            .text(\.researchQuestion,"Central research question?"),
            .text(\.hypothesis,"Hypothesis?"),
            .text(\.domain,"Discipline/subfield?"),
            .text(\.priorWork,"Relevant prior work?"),
            .text(\.contribution,"Potential contribution?")
        ]
        if idea.potentialMediums.contains("Theory") { q += [.text(\.assumptions,"Core assumptions?"), .text(\.predictions,"Distinct predictions?")] }
        if idea.potentialMediums.contains("Experiment") {
            q += [.text(\.iv,"Independent variables?"), .text(\.dv,"Dependent variables?"), .text(\.method,"Method/protocol?"), .text(\.ethics,"Ethics/safety?")]
        }
        if idea.potentialMediums.contains("Survey") { q += [.text(\.population,"Target population?"), .text(\.sampling,"Sampling strategy?"), .text(\.constructs,"Key constructs/instruments?")] }
    }
    if idea.potentialMediums.contains("Wearable") { q.append(.text(\.constraintsHW,"Wearable fit and duty cycle?")) }
    if idea.potentialMediums.contains("IoT") { q.append(.text(\.interfaces,"Connectivity plan: Wi-Fi/BLE/Cellular?")) }
    return q
}

func creativePrompts(_ ct: Idea.ContentType) -> [Question] {
    switch ct {
    case .completedManuscript:
        return [
            .text(\.premise,"Premise in one line?"),
            .text(\.theme,"Theme?"),
            .text(\.logline,"Logline?"),
            .text(\.threeAct,"High-level structure?"),
            .text(\.audience,"Audience?"),
            .text(\.polishingNotes,"What remains before submission?")
        ]
    case .fullChapter, .draftChapter:
        return [
            .text(\.chapterNumber,"Chapter number or title?"),
            .text(\.protagonist,"POV character?"),
            .text(\.sceneGoals,"What must change in this chapter?"),
            .text(\.conflictBeats,"Key beats/conflicts?"),
            .text(\.linkPrevNext,"Link from/to adjacent chapters?")
        ]
    case .detailedOutline:
        return [.text(\.logline,"Logline?"), .text(\.threeAct,"Acts and turns?"), .text(\.chapterMap,"Chapter map / beat sheet?")]
    case .sceneSummary:
        return [.text(\.scenePurpose,"Scene purpose?"), .text(\.locationTime,"Where/when?"), .text(\.reversals,"Beat progression/reversal?")]
    case .characterProfile:
        return [.text(\.protagonist,"Name, role, misbelief?"), .text(\.arc,"Arc: want vs need?"), .text(\.relationships,"Key relationships?")]
    case .settingDescription:
        return [.text(\.setting,"Place, era, rules?"), .text(\.sensoryDetails,"Sensory details and mood?")]
    case .dialogueSnippet:
        return [.text(\.voices,"Who is speaking and subtext?"), .text(\.sceneHook,"Where could this live?")]
    case .plotPoint:
        return [.text(\.beatType,"Beat type (inciting, midpoint, etc.)?"), .text(\.stakes,"Stakes and consequence?")]
    case .brainstormList, .nightJotting, .conceptNote:
        return [.text(\.premise,"Premise in one line?"), .text(\.theme,"Theme?"), .text(\.genre,"Genre and tone?"), .text(\.audience,"Audience?")]
    default:
        return [.text(\.premise,"Premise in one line?")]
    }
}

func suggestContentType(category: Idea.Category, text: String) -> Idea.ContentType? {
    let t = text.lowercased()
    switch category {
    case .creative:
        if t.contains("dialogue") { return .dialogueSnippet }
        if t.contains("character") { return .characterProfile }
        if t.contains("outline") { return .detailedOutline }
        if t.contains("scene") { return .sceneSummary }
        if t.contains("chapter") || t.contains("draft") { return .draftChapter }
        if t.contains("plot") { return .plotPoint }
        return .conceptNote
    case .software:
        if t.contains("api") { return .apiSpec }
        if t.contains("mockup") || t.contains("wireframe") { return .uiUxMockup }
        if t.contains("mvp") { return .mvp }
        return .featureList
    case .hardware:
        if t.contains("cad") || t.contains("schematic") { return .productSpec }
        return .conceptSketch
    case .scientific:
        if t.contains("hypothesis") || t.contains("theory") { return .theory }
        if t.contains("survey") { return .survey }
        if t.contains("experiment") { return .experiment }
        if t.contains("paper") || t.contains("manuscript") { return .researchPaper }
        return .shortEssay
    case .platform:
        return .conceptDoc
    }
}

func completionEstimate(for idea: Idea) -> Int {
    let base = Int((Double(idea.stage.rawValue) - 1.0) / 9.0 * 100.0)
    if idea.category == .creative && idea.contentType == .completedManuscript && idea.stage.rawValue >= Idea.Stage.finalDraft.rawValue { return max(base, 90) }
    if idea.category == .software && (idea.contentType == .releaseCandidate || idea.contentType == .polishedRelease) { return max(base, 85) }
    return base
}
