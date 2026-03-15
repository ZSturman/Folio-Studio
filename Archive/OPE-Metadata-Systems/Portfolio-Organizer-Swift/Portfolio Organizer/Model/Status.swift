//
//  Status.swift
//  Portfolio Organizer
//
//  Created by Zachary Sturman on 9/29/25.
//

import Foundation

enum MainStatus: String, Codable, CaseIterable {
    case idea = "idea"
    case onHold = "on_hold"
    case inProgress = "in_progress"
    case done = "done"
    case archived = "archived"
}


struct LabeledOption: Equatable {
    let value: String
    let label: String
}

struct SubStatusOptions {
    static func options(for status: MainStatus, domain: String) -> [LabeledOption] {
        let d = domain.lowercased()
        switch status {
        case .done:
            switch d {
            case "creative":
                return [
                    .init(value: "on_display", label: "On Display"),
                    .init(value: "published", label: "Published"),
                    .init(value: "released", label: "Released"),
                    .init(value: "submitted", label: "Submitted"),
                    .init(value: "live", label: "Live"),
                    .init(value: "other", label: "Other…")
                ]
            case "technology":
                return [
                    .init(value: "live", label: "Live"),
                    .init(value: "deployed", label: "Deployed"),
                    .init(value: "released", label: "Released"),
                    .init(value: "published", label: "Published"),
                    .init(value: "submitted", label: "Submitted"),
                    .init(value: "other", label: "Other…")
                ]
            case "expository":
                return [
                    .init(value: "published", label: "Published"),
                    .init(value: "presented", label: "Presented"),
                    .init(value: "exhibited", label: "Exhibited"),
                    .init(value: "submitted", label: "Submitted"),
                    .init(value: "on_display", label: "On Display"),
                    .init(value: "other", label: "Other…")
                ]
            default:
                return [
                    .init(value: "published", label: "Published"),
                    .init(value: "released", label: "Released"),
                    .init(value: "submitted", label: "Submitted"),
                    .init(value: "live", label: "Live"),
                    .init(value: "on_display", label: "On Display"),
                    .init(value: "other", label: "Other…")
                ]
            }
        case .archived:
            switch d {
            case "creative":
                return [
                    .init(value: "done_not_shared", label: "Archived (Not Shared)"),
                    .init(value: "abandoned", label: "Abandoned"),
                    .init(value: "on_hold_indefinitely", label: "On Hold (Indefinite)"),
                    .init(value: "scrap_for_parts", label: "Scrap for Parts"),
                    .init(value: "migrated", label: "Migrated"),
                    .init(value: "other", label: "Other…")
                ]
            case "technology":
                return [
                    .init(value: "deprecated", label: "Deprecated"),
                    .init(value: "abandoned", label: "Abandoned"),
                    .init(value: "on_hold_indefinitely", label: "On Hold (Indefinite)"),
                    .init(value: "scrap_for_parts", label: "Scrap for Parts"),
                    .init(value: "migrated", label: "Migrated"),
                    .init(value: "other", label: "Other…")
                ]
            case "expository":
                return [
                    .init(value: "out_of_circulation", label: "Out of Circulation"),
                    .init(value: "superseded", label: "Superseded"),
                    .init(value: "abandoned", label: "Abandoned"),
                    .init(value: "archived_private", label: "Archived (Private)"),
                    .init(value: "other", label: "Other…")
                ]
            default:
                return [
                    .init(value: "abandoned", label: "Abandoned"),
                    .init(value: "on_hold_indefinitely", label: "On Hold (Indefinite)"),
                    .init(value: "scrap_for_parts", label: "Scrap for Parts"),
                    .init(value: "migrated", label: "Migrated"),
                    .init(value: "other", label: "Other…")
                ]
            }
        case .onHold:
            switch d {
            case "creative":
                return [
                    .init(value: "not_started", label: "Not Started"),
                    .init(value: "needs_refactor", label: "Needs Refactor"),
                    .init(value: "blocked", label: "Blocked"),
                    .init(value: "researching", label: "Researching"),
                    .init(value: "other", label: "Other…")
                    
                ]
                
            case "technology":
                return [
                    .init(value: "not_started", label: "Not Started"),
                    .init(value: "needs_refactor", label: "Needs Refactor"),
                    .init(value: "waiting_on_dependencies", label: "Waiting on Dependencies"),
                    .init(value: "researching", label: "Researching"),
                    .init(value: "other", label: "Other…")
                ]
            case "expository":
                return [
                    .init(value: "not_started", label: "Not Started"),
                    .init(value: "researching", label: "Researching"),
                    .init(value: "needs_data", label: "Needs Data"),
                    .init(value: "other", label: "Other…")
                ]
            default:
                return [
                    .init(value: "not_started", label: "Not Started"),
                    .init(value: "needs_refactor", label: "Needs Refactor"),
                    .init(value: "researching", label: "Researching"),
                    .init(value: "other", label: "Other…")
                ]
                
            }

        case .inProgress:
            return []
        case .idea:
            switch d {
            case "creative":
                return [
                    .init(value: "reference_only", label: "Reference Only"),
                    .init(value: "scribble", label: "Scribble"),
                    .init(value: "doodle", label: "Doodle"),
                    .init(value: "hook", label: "Hook"),
                    .init(value: "concept", label: "Concept"),
                    .init(value: "inspiration", label: "Inspiration"),
                    .init(value: "jumping_off_point", label: "Jumping-off point"),
                    .init(value: "other", label: "Other…")
                ]
            case "technology":
                return [
                    .init(value: "reference_only", label: "Reference Only"),
    
                    .init(value: "hook", label: "Hook"),
           
                    .init(value: "concept", label: "Concept"),
                    .init(value: "inspiration", label: "Inspiration"),
                    .init(value: "potential_feature", label: "Potential Feature"),
                    .init(value: "potential_app", label: "Potential App"),
                    .init(value: "potential_market", label: "Potential Market"),
                    .init(value: "jumping_off_point", label: "Jumping-off point"),
                   
                    .init(value: "other", label: "Other…")
                ]
            case "expository":
                return [
                    .init(value: "reference_only", label: "Reference Only"),

                    .init(value: "research_question", label: "Research Question"),
                    .init(value: "whiteboard_note", label: "Whiteboard Note"),
                    .init(value: "tentative_hypothesis", label: "Tentative Hypothesis"),
                    .init(value: "thought_experiment", label: "Thought Experiment"),
                    .init(value: "problem_statement_draft", label: "Problem Statement Draft"),
                    .init(value: "speculative_angle", label: "Speculative Angle"),
                    .init(value: "proto_theory", label: "Proto-theory"),
                    .init(value: "causal_guess", label: "Causal Guess"),
                    .init(value: "speculation", label: "Speculation"),
                    .init(value: "rough_plan", label: "Rough Plan"),
                    .init(value: "other", label: "Other…")
                ]
            default:
                return [
                    .init(value: "reference_only", label: "Reference Only"),
                   
                    .init(value: "back_of_napkin", label: "Back-of-napkin"),
                    .init(value: "late_night_thought", label: "Late-night thought"),
                    .init(value: "shower_thought", label: "Shower-Thought"),
                    
                    .init(value: "other", label: "Other…")
                ]
            }

        }
    }

    static func label(for status: MainStatus, domain: String, value: String?) -> String? {
        guard let value = value, !value.isEmpty else { return nil }
        let opts = options(for: status, domain: domain)
        if let match = opts.first(where: { $0.value == value }) {
            return match.label
        }
        // Not a known option: treat as custom text
        return value
    }
}

