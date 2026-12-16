//
//  L10n.swift
//  Tracker
//
//  Created by Eduard Ptushko on 14.12.2026.
//

import Foundation

enum L10n {
    enum Common {
        static let error = String(localized: "common.error")
        static let ok = String(localized: "common.ok")
        static let delete = String(localized: "common.delete")
        static let cancel = String(localized: "common.cancel")
        static let edit = String(localized: "common.edit")
        static let done = String(localized: "common.done")
        static let save = String(localized: "common.save")
        static let create = String(localized: "common.create")
    }

    enum Trackers {
        static let title = String(localized: "trackers.title")
        static let search = String(localized: "trackers.search")
        static let pinned = String(localized: "trackers.pinned")
        static let unpinTitle = String(localized: "trackers.unpinTitle")
        static let pinTitle = String(localized: "trackers.pinTitle")
        static let emptySearch = String(localized: "trackers.emptySearch")
        static let emptyState = String(localized: "trackers.emptyState")
        static let deleteConfirmation = String(
            localized: "trackers.deleteConfirmation"
        )
        static func daysCount(_ count: Int) -> String {
            let format = NSLocalizedString(
                "trackers.days_count",
                comment: "Number of completed days"
            )
            return String.localizedStringWithFormat(format, count)
        }
    }

    enum Category {
        static let title = String(localized: "category.title")
        static let newTitle = String(localized: "category.newTitle")
        static let editTitle = String(localized: "category.editTitle")
        static let addTitle = String(localized: "category.addTitle")
        static let newPlaceholder = String(localized: "category.newPlaceholder")
        static let emptyState = String(localized: "category.emptyState")
        static let message = String(localized: "category.message")
        static let editPlaceholder = String(
            localized: "category.editPlaceholder"
        )
    }

    enum ConfigureTracker {
        static let newHabitTitle = String(
            localized: "configureTracker.newHabitTitle"
        )
        static let newEventTitle = String(
            localized: "configureTracker.newEventTitle"
        )
        static let editHabitTitle = String(
            localized: "configureTracker.editHabitTitle"
        )
        static let editEventTitle = String(
            localized: "configureTracker.editEventTitle"
        )
        static let defaultPlaceholder = String(
            localized: "configureTracker.defaultPlaceholder"
        )
        static let color = String(
            localized: "configureTracker.color"
        )
        static let emoji = String(
            localized: "configureTracker.emoji"
        )

        static func limitError(_ limit: Int) -> String {
            String(
                format: String(localized: "trackerInput.characterLimitError"),
                limit
            )
        }
    }

    enum TrackerType {
        static let title = String(localized: "trackerType.title")
        static let habitTitle = String(localized: "trackerType.habitTitle")
        static let irregularEventTitle = String(
            localized: "trackerType.irregularEventTitle"
        )
    }

    enum Schedule {
        static let title = String(localized: "schedule.title")
    }

    enum Statistics {
        static let title = String(localized: "statistics.title")
        static let emptyState = String(localized: "statistics.emptyState")
        static let bestPeriod = String(localized: "statistics.bestPeriod")
        static let perfectDays = String(localized: "statistics.perfectDays")
        static let completed = String(localized: "statistics.completed")
        static let average = String(localized: "statistics.average")
    }

    enum Onboarding {
        static let page1Title = String(localized: "onboarding.page1.title")
        static let page2Title = String(localized: "onboarding.page2.title")
        static let buttonTitle = String(localized: "onboarding.button.title")
    }

    enum Weekday {
        static let monday = String(localized: "weekday.monday")
        static let tuesday = String(localized: "weekday.tuesday")
        static let wednesday = String(localized: "weekday.wednesday")
        static let thursday = String(localized: "weekday.thursday")
        static let friday = String(localized: "weekday.friday")
        static let saturday = String(localized: "weekday.saturday")
        static let sunday = String(localized: "weekday.sunday")

        enum Short {
            static let monday = String(localized: "weekday.short.monday")
            static let tuesday = String(localized: "weekday.short.tuesday")
            static let wednesday = String(localized: "weekday.short.wednesday")
            static let thursday = String(localized: "weekday.short.thursday")
            static let friday = String(localized: "weekday.short.friday")
            static let saturday = String(localized: "weekday.short.saturday")
            static let sunday = String(localized: "weekday.short.sunday")
        }
    }

    enum Filters {
        static let title = String(localized: "filters.title")
        static let allTrackers = String(localized: "filters.allTrackers")
        static let todayTrackers = String(localized: "filters.todayTrackers")
        static let completed = String(localized: "filters.completed")
        static let uncompleted = String(localized: "filters.uncompleted")
    }
}
