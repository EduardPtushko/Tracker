//
//  TrackersViewModel.swift
//  Tracker
//
//  Created by Eduard Ptushko on 30.11.2026.
//

import Foundation

final class TrackersViewModel {
    var onTrackersUpdated: Binding<Void>?
    var onDateUpdated: Binding<Date>?
    var onError: Binding<String>?

    // MARK: - Private Properties

    private let dataStore: TrackerDataStoreProtocol
    private let filterStorage: FilterStorageProtocol
    private var storeObserver: NSObjectProtocol?

    private(set) var visibleCategories: [TrackerCategory] = [] {
        didSet {
            onTrackersUpdated?(())
        }
    }

    private(set) var hasTrackersForSelectedDateIgnoringFilters = false
    private(set) var currentDate: Date = Date()
    private var searchText: String = ""
    private(set) var selectedFilter: Filter {
        didSet {
            filterStorage.savedFilter = selectedFilter
        }
    }

    var hasAnyTrackersForSelectedDate: Bool {
        !visibleCategories.isEmpty
    }

    var isSearchActive: Bool {
        !searchText.isEmpty
    }

    var isFilterActive: Bool {
        selectedFilter.isActive
    }

    // MARK: - Init

    init(
        dataStore: TrackerDataStoreProtocol = TrackerDataStore(),
        filterStorage: FilterStorageProtocol = FiltersStorage()
    ) {
        self.dataStore = dataStore
        self.filterStorage = filterStorage
        self.selectedFilter = filterStorage.savedFilter
        observeTracker()
    }

    deinit {
        if let storeObserver {
            NotificationCenter.default.removeObserver(storeObserver)
        }
    }

    // MARK: - Public Methods

    func viewDidLoad() {
        updateVisibleTrackers()
    }

    func deleteTracker(with id: UUID) {
        do {
            try dataStore.deleteTracker(id: id)
        } catch {
            onError?(error.localizedDescription)
        }
    }

    func updateDate(_ date: Date) {
        currentDate = date
        updateVisibleTrackers()
    }

    func updateFilter(_ filter: Filter) {
        selectedFilter = filter
        if selectedFilter == .trackersForToday {
            let today = Date()
            currentDate = today
            onDateUpdated?(today)
        }

        updateVisibleTrackers()
    }

    func updateSearchText(_ text: String?) {
        searchText = (text ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
        updateVisibleTrackers()
    }

    func makeTrackerCreationDataStore() -> TrackerDataStoreProtocol {
        dataStore
    }

    func togglePin(for trackerId: UUID) {
        do {
            try dataStore.togglePin(for: trackerId)
        } catch {
            onError?(error.localizedDescription)
        }
    }

    func toggleRecord(for trackerId: UUID) {
        do {
            try dataStore.toggleRecord(for: trackerId, on: currentDate)
        } catch {
            onError?(error.localizedDescription)
        }
    }

    func numberOfSections() -> Int {
        visibleCategories.count
    }

    func numberOfItems(in section: Int) -> Int {
        guard visibleCategories.indices.contains(section) else { return 0 }
        return visibleCategories[section].trackers.count
    }

    func categoryTitle(at section: Int) -> String {
        guard visibleCategories.indices.contains(section) else { return "" }
        return visibleCategories[section].title
    }

    func trackerForEditing(id: UUID) -> (
        tracker: Tracker, category: String, completedDaysCount: Int
    )? {
        for category in dataStore.fetchCategories() {
            if let tracker = category.trackers.first(where: { $0.id == id }) {
                let days = dataStore.completedDaysCount(for: id)
                return (
                    tracker: tracker, category: category.title,
                    completedDaysCount: days
                )
            }
        }
        return nil
    }

    func cellViewModel(section: Int, item: Int) -> TrackerCellViewModel? {
        guard
            visibleCategories.indices.contains(section),
            visibleCategories[section].trackers.indices.contains(item)
        else { return nil }

        let tracker = visibleCategories[section].trackers[
            item
        ]
        let isCompletedToday = dataStore.isTrackerCompleted(
            id: tracker.id,
            on: currentDate
        )
        let completedDaysCount = dataStore.completedDaysCount(for: tracker.id)
        let isFutureDate =
            Calendar.current.compare(
                currentDate,
                to: Date(),
                toGranularity: .day
            ) == .orderedDescending

        return TrackerCellViewModel(
            tracker: tracker,
            isCompleted: isCompletedToday,
            completedDays: completedDaysCount,
            isCompletionEnabled: !isFutureDate
        )
    }

    // MARK: - Private Methods

    private func observeTracker() {
        storeObserver = NotificationCenter.default.addObserver(
            forName: .trackerDataStoreDidUpdate,
            object: dataStore,
            queue: .main,
            using: { [weak self] _ in
                guard let self else { return }
                updateVisibleTrackers()
            }
        )
    }

    private func updateVisibleTrackers() {
        let allCategories = dataStore.fetchCategories()
        let weekday = Calendar.current.component(.weekday, from: currentDate)
        guard let weekDay = WeekDay(rawValue: weekday) else { return }

        var pinnedTrackers: [Tracker] = []
        var anyTrackerForDate = false

        let regularCategories = allCategories.compactMap { category in
            let filteredTrackers = category.trackers.filter { tracker in

                let matchesDate: Bool

                if let schedule = tracker.schedule {
                    matchesDate = schedule.contains(weekDay)
                } else {
                    let isCompletedOnSelectedDate =
                        dataStore.isTrackerCompleted(
                            id: tracker.id,
                            on: currentDate
                        )
                    let isCompletedEver =
                        dataStore.completedDaysCount(for: tracker.id) > 0
                    matchesDate = isCompletedOnSelectedDate || !isCompletedEver
                }

                if matchesDate {
                    anyTrackerForDate = true
                }

                let matchedFilter: Bool
                switch selectedFilter {
                case .allTrackers, .trackersForToday:
                    matchedFilter = true
                case .endedTrackers:
                    matchedFilter = dataStore.isTrackerCompleted(
                        id: tracker.id,
                        on: currentDate
                    )
                case .notEndedTrackers:
                    matchedFilter = !dataStore.isTrackerCompleted(
                        id: tracker.id,
                        on: currentDate
                    )
                }

                let matchesSearch =
                    searchText.isEmpty
                    || tracker.name.lowercased().contains(searchText)

                guard matchesDate && matchesSearch && matchedFilter else {
                    return false
                }

                if tracker.isPinned {
                    pinnedTrackers.append(tracker)
                    return false
                }

                return true
            }

            return filteredTrackers.isEmpty
                ? nil
                : TrackerCategory(
                    title: category.title,
                    trackers: filteredTrackers
                )
        }

        hasTrackersForSelectedDateIgnoringFilters = anyTrackerForDate

        if pinnedTrackers.isEmpty {
            visibleCategories = regularCategories
        } else {
            let pinnedCategory = TrackerCategory(
                title: L10n.Trackers.pinned,
                trackers: pinnedTrackers
            )
            visibleCategories = [pinnedCategory] + regularCategories
        }
    }
}
