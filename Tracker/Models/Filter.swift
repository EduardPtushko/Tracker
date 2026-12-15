//
//  Filter.swift
//  Tracker
//
//  Created by Eduard Ptushko on 09.12.2026.
//

import Foundation

enum Filter: Int, CaseIterable {
    case allTrackers
    case trackersForToday
    case endedTrackers
    case notEndedTrackers

    var title: String {
        switch self {
        case .allTrackers: L10n.Filters.allTrackers
        case .trackersForToday: L10n.Filters.todayTrackers
        case .endedTrackers: L10n.Filters.completed
        case .notEndedTrackers: L10n.Filters.uncompleted
        }
    }

    var isActive: Bool {
        self == .endedTrackers || self == .notEndedTrackers
    }
}
