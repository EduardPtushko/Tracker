//
//  StatisticsViewModel.swift
//  Tracker
//
//  Created by Eduard Ptushko on 08.12.2026.
//

import Foundation

final class StatisticsViewModel {

    enum Indicator: Int, CaseIterable {
        case bestPeriod
        case perfectDay
        case finishedTrackers
        case averageCount

        var title: String {
            switch self {
            case .bestPeriod: L10n.Statistics.bestPeriod
            case .perfectDay: L10n.Statistics.perfectDays
            case .finishedTrackers: L10n.Statistics.completed
            case .averageCount: L10n.Statistics.average
            }
        }
    }

    private let calendar = Calendar.current
    var indicatorsCount: Int {
        Indicator.allCases.count
    }

    // MARK: - Callbacks

    var dataStoreChanged: Binding<Void>?

    // MARK: - Private Properties

    private let dataStore: TrackerDataStoreProtocol
    private var storeObserver: NSObjectProtocol?
    private var records: [TrackerRecord] = []
    private var trackers: [Tracker] = []

    // MARK: - Init

    init(dataStore: TrackerDataStoreProtocol = TrackerDataStore()) {
        self.dataStore = dataStore
        loadData()
        observeStore()
    }

    deinit {
        if let storeObserver {
            NotificationCenter.default.removeObserver(storeObserver)
        }
    }

    // MARK: - Private Methods

    private func loadData() {
        records = dataStore.fetchRecords()
        trackers = dataStore.fetchTrackers()
    }

    private func observeStore() {
        storeObserver = NotificationCenter.default.addObserver(
            forName: .trackerDataStoreDidUpdate,
            object: dataStore,
            queue: .main,
            using: { [weak self] _ in
                self?.loadData()
                self?.dataStoreChanged?(())
            }
        )
    }

    private func bestPeriodCount() -> Int {
        guard !records.isEmpty else { return 0 }
        let uniqueDays = Set(records.map { calendar.startOfDay(for: $0.date) })
            .sorted()

        var maxStreak = 1
        var currentStreak = 1

        for index in 1..<uniqueDays.count {
            let previousDay = uniqueDays[index - 1]
            let currentDay = uniqueDays[index]

            if let dayDifference = calendar.dateComponents(
                [.day],
                from: previousDay,
                to: currentDay
            ).day,
                dayDifference == 1
            {
                currentStreak += 1
                maxStreak = max(maxStreak, currentStreak)
            } else {
                currentStreak = 1
            }
        }

        return maxStreak
    }

    private func perfectDaysCount() -> Int {
        guard !records.isEmpty, !trackers.isEmpty else { return 0 }
        guard !records.isEmpty, !trackers.isEmpty else { return 0 }

        let recordsByDay = Dictionary(grouping: records) {
            calendar.startOfDay(for: $0.date)
        }

        var perfectDays = 0

        for (day, dayRecords) in recordsByDay {
            let weekdayNumber = calendar.component(.weekday, from: day)
            guard let weekDay = WeekDay(rawValue: weekdayNumber) else {
                continue
            }

            let scheduledTrackers = trackers.filter { tracker in
                tracker.schedule?.contains(weekDay) ?? false
            }

            guard !scheduledTrackers.isEmpty else { continue }

            let completedIDs = Set(dayRecords.map(\.id))
            let scheduledIDs = Set(scheduledTrackers.map(\.id))

            if scheduledIDs.isSubset(of: completedIDs) {
                perfectDays += 1
            }
        }

        return perfectDays
    }

    private func trackersEndedCount() -> Int {
        records.count
    }

    private func averageFinishedTrackersDayCount() -> Int {
        guard !records.isEmpty else { return 0 }

        let recordsByDay = Dictionary(grouping: records) {
            calendar.startOfDay(for: $0.date)
        }

        return Int(
            (Double(records.count) / Double(recordsByDay.count)).rounded()
        )
    }

    // MARK: - Public Methods

    func isStatisticsAvailable() -> Bool {
        !records.isEmpty
    }

    func makeForCell(index: Int) -> (value: String, title: String) {
        guard let indicator = Indicator(rawValue: index) else {
            return ("0", "")
        }

        let value: Int
        switch indicator {
        case .bestPeriod: value = bestPeriodCount()
        case .perfectDay: value = perfectDaysCount()
        case .finishedTrackers: value = trackersEndedCount()
        case .averageCount: value = averageFinishedTrackersDayCount()
        }

        return ("\(value)", indicator.title)
    }
}
