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
        L10n.Trackers.daysCount(completedDays)
    }
}
