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
        case .allTrackers: "Все трекеры"
        case .trackersForToday: "Трекеры на сегодня"
        case .endedTrackers: "Завершенные"
        case .notEndedTrackers: "Не завершенные"
        }
    }

    var isActive: Bool {
        self == .endedTrackers || self == .notEndedTrackers
    }
}
