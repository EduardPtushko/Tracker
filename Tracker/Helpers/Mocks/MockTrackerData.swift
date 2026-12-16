//
//  MockTrackerData.swift
//  Tracker
//
//  Created by Eduard Ptushko on 02.11.2026.
//

import UIKit

#if DEBUG
    struct MockTrackerData {

        private static let waterTrackerId = UUID()
        private static let runTrackerId = UUID()
        private static let swiftTrackerId = UUID()
        private static let bookTrackerId = UUID()

        static let defaultCategory = "Важное"

        static let tracker = Tracker(
            id: UUID(),
            name: "Learn iOS Architecture",
            color: .selection1,
            emoji: TrackerDesignConstants.emojis[14],
            schedule: [WeekDay.friday],
            isPinned: false
        )

        static let pinnedTracker = Tracker(
            id: swiftTrackerId,
            name: "Учить Swift",
            color: .selection10,
            emoji: TrackerDesignConstants.emojis[6],
            schedule: [
                .monday, .tuesday, .wednesday, .thursday, .friday,
            ],
            isPinned: true
        )

        static let irregularTracker = Tracker(
            id: UUID(),
            name: "Read a book",
            color: .selection3,
            emoji: TrackerDesignConstants.emojis[3],
            schedule: nil,
            isPinned: false
        )

        static let categories: [TrackerCategory] = [
            TrackerCategory(
                title: "Спорт и здоровье",
                trackers: [
                    Tracker(
                        id: runTrackerId,
                        name: "Утренняя пробежка",
                        color: .selection15,
                        emoji: TrackerDesignConstants.emojis[8],
                        schedule: [.monday, .wednesday, .friday],
                        isPinned: false
                    ),
                    Tracker(
                        id: waterTrackerId,
                        name: "Выпить 2л воды",
                        color: .selection4,
                        emoji: TrackerDesignConstants.emojis[10],
                        schedule: Set(WeekDay.allCases),
                        isPinned: false
                    ),
                ]
            ),

            TrackerCategory(
                title: "Обучение",
                trackers: [
                    Tracker(
                        id: swiftTrackerId,
                        name: "Учить Swift",
                        color: .selection13,
                        emoji: TrackerDesignConstants.emojis[3],
                        schedule: [
                            .monday, .tuesday, .wednesday, .thursday, .friday,
                        ],
                        isPinned: true
                    ),
                    Tracker(
                        id: bookTrackerId,
                        name: "Чтение книги",
                        color: .selection2,
                        emoji: TrackerDesignConstants.emojis[0],
                        schedule: Set(WeekDay.allCases),
                        isPinned: false
                    ),
                ]
            ),
        ]

        static let completedTrackers: [TrackerRecord] = [
            TrackerRecord(id: waterTrackerId, date: Date()),
            TrackerRecord(id: waterTrackerId, date: Date.daysAgo(1)),
            TrackerRecord(id: bookTrackerId, date: Date()),
            TrackerRecord(id: runTrackerId, date: Date.daysAgo(1)),
            TrackerRecord(id: runTrackerId, date: Date.daysAgo(3)),
        ]
    }
#endif
