//
//  TrackerCellViewModel.swift
//  Tracker
//
//  Created by Eduard Ptushko on 01.12.2026.
//

import UIKit

struct TrackerCellViewModel {
    let id: UUID
    let title: String
    let emoji: String
    let color: UIColor
    let schedule: Set<WeekDay>?
    let isPinned: Bool
    let completedDays: Int
    let isCompleted: Bool
    let isCompletionEnabled: Bool

    init(
        tracker: Tracker,
        isCompleted: Bool,
        completedDays: Int,
        isCompletionEnabled: Bool = true,
    ) {
        self.id = tracker.id
        self.title = tracker.name
        self.emoji = tracker.emoji
        self.color = tracker.color
        self.schedule = tracker.schedule
        self.isPinned = tracker.isPinned
        self.completedDays = completedDays
        self.isCompleted = isCompleted
        self.isCompletionEnabled = isCompletionEnabled
    }
    
    var completedDaysText: String {
        Self.formatDaysString(for: completedDays)
    }

    private static func formatDaysString(for days: Int) -> String {
        let remainder10 = days % 10
        let remainder100 = days % 100

        if remainder100 >= 11 && remainder100 <= 19 {
            return "\(days) дней"
        }

        switch remainder10 {
        case 1:
            return "\(days) день"
        case 2, 3, 4:
            return "\(days) дня"
        default:
            return "\(days) дней"
        }
    }
}
