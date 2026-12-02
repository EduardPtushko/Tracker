//
//  TrackerDataStore.swift
//  Tracker
//
//  Created by Eduard Ptushko on 18.11.2026.
//

import CoreData
import Foundation

extension Notification.Name {
    static let trackerDataStoreDidUpdate = Notification.Name(
        "trackerDataStoreDidUpdate"
    )
}

protocol TrackerDataStoreProtocol: AnyObject {

    func fetchCategories() -> [TrackerCategory]
    func addCategory(title: String) throws
    func deleteCategory(title: String) throws
    func deleteAllCategories() throws
    func updateCategory(oldTitle: String, newTitle: String) throws

    func fetchTrackers() -> [Tracker]
    func addTracker(
        _ tracker: Tracker,
        toCategoryWithTitle categoryTitle: String
    ) throws
    func deleteTracker(id: UUID) throws
    func togglePin(for id: UUID) throws
    func updateTracker(
        _ tracker: Tracker,
        inCategoryWithTitle categoryTitle: String
    ) throws

    func fetchRecords() -> [TrackerRecord]
    func toggleRecord(for trackerId: UUID, on date: Date) throws
    func isTrackerCompleted(id: UUID, on date: Date) -> Bool
    func completedDaysCount(for trackerId: UUID) -> Int
}

final class TrackerDataStore: TrackerDataStoreProtocol {

    private let context: NSManagedObjectContext
    private let categoryStore: TrackerCategoryStore
    private let trackerStore: TrackerStore
    private let recordStore: TrackerRecordStore

    private var isPerformingBatchUpdate = false
    private var hasPendingUpdateNotification = false

    init(context: NSManagedObjectContext = CoreDataStack.shared.viewContext) {
        self.context = context
        self.categoryStore = TrackerCategoryStore(context: context)
        self.trackerStore = TrackerStore(context: context)
        self.recordStore = TrackerRecordStore(context: context)

        self.categoryStore.delegate = self
        self.trackerStore.delegate = self
        self.recordStore.delegate = self
    }

    // MARK: - Categories

    func fetchCategories() -> [TrackerCategory] {
        categoryStore.fetchCategories()
    }

    func addCategory(title: String) throws {
        try performWithRollback {
            try categoryStore.addCategory(title: title)
        }
    }

    func updateCategory(oldTitle: String, newTitle: String) throws {
        try performWithRollback {
            try categoryStore.updateCategory(
                oldTitle: oldTitle,
                newTitle: newTitle
            )
        }
    }

    func deleteAllCategories() throws {
        try performWithRollback {
            try categoryStore.deleteAll()
        }
    }

    func deleteCategory(title: String) throws {
        try performWithRollback {
            try categoryStore.deleteCategory(title: title)
        }
    }

    // MARK: - Trackers

    func fetchTrackers() -> [Tracker] {
        trackerStore.fetchTrackers()
    }

    func addTracker(
        _ tracker: Tracker,
        toCategoryWithTitle categoryTitle: String
    ) throws {
        try performWithRollback {
            let categoryEntity = try fetchOrCreateCategoryEntity(
                title: categoryTitle
            )
            try trackerStore.addTracker(tracker, category: categoryEntity)
        }
    }

    func deleteTracker(id: UUID) throws {
        try performWithRollback {
            try trackerStore.deleteTracker(id: id)
        }
    }

    func togglePin(for id: UUID) throws {
        try performWithRollback {
            try trackerStore.togglePin(for: id)
        }
    }

    func updateTracker(
        _ tracker: Tracker,
        inCategoryWithTitle categoryTitle: String
    ) throws {
        try performWithRollback {
            let categoryEntity = try fetchOrCreateCategoryEntity(
                title: categoryTitle
            )
            try trackerStore.updateTracker(
                with: tracker,
                category: categoryEntity
            )
        }
    }

    // MARK: - Records

    func fetchRecords() -> [TrackerRecord] {
        recordStore.fetchRecords()
    }

    func toggleRecord(for trackerId: UUID, on date: Date) throws {
        try performWithRollback {
            let record = TrackerRecord(id: trackerId, date: date)

            if recordStore.isRecordExists(id: trackerId, on: date) {
                try recordStore.deleteRecord(record)
            } else {
                let trackerEntity = try trackerStore.fetchTrackerEntity(
                    id: trackerId
                )
                try recordStore.addRecord(record, for: trackerEntity)
            }
        }
    }

    func isTrackerCompleted(id: UUID, on date: Date) -> Bool {
        recordStore.isRecordExists(id: id, on: date)
    }
    func completedDaysCount(for trackerId: UUID) -> Int {
        recordStore.completedDaysCount(for: trackerId)
    }

    // MARK: - Private Helpers

    private func fetchOrCreateCategoryEntity(title: String) throws
        -> TrackerCategoryEntity
    {
        do {
            return try categoryStore.fetchCategoryEntity(title: title)
        } catch {
            try categoryStore.addCategory(title: title)
            return try categoryStore.fetchCategoryEntity(title: title)
        }
    }

    private func performWithRollback(_ operation: () throws -> Void) throws {
        isPerformingBatchUpdate = true
        hasPendingUpdateNotification = false

        defer {
            isPerformingBatchUpdate = false
            if hasPendingUpdateNotification {
                hasPendingUpdateNotification = false
                notifyDidUpdate()
            }
        }

        do {
            try operation()
            if context.hasChanges {
                try context.save()
            }
        } catch {
            hasPendingUpdateNotification = false
            context.rollback()
            throw error
        }
    }

    private func notifyDidUpdate() {
        if isPerformingBatchUpdate {
            hasPendingUpdateNotification = true
            return
        }

        NotificationCenter.default
            .post(
                name: .trackerDataStoreDidUpdate,
                object: self
            )
    }
}

// MARK: - Internal Store Delegates

extension TrackerDataStore: TrackerCategoryStoreDelegate {
    func trackerCategoryStoreDidUpdate() {
        notifyDidUpdate()
    }
}

extension TrackerDataStore: TrackerStoreDelegate {
    func trackerStoreDidUpdate() {
        notifyDidUpdate()
    }
}

extension TrackerDataStore: TrackerRecordStoreDelegate {
    func trackerRecordStoreDidUpdate() {
        notifyDidUpdate()
    }
}

#if DEBUG
    extension TrackerDataStore {
        static var preview: TrackerDataStore {
            TrackerDataStore(context: CoreDataStack.preview.viewContext)
        }

        static var emptyPreview: TrackerDataStore {
            TrackerDataStore(context: CoreDataStack(inMemory: true).viewContext)
        }

        func seedMockDataIfNeeded() {
            guard fetchCategories().isEmpty else { return }

            do {
                try performWithRollback {
                    for category in MockTrackerData.categories {
                        try categoryStore.addCategory(title: category.title)
                        let categoryEntity =
                            try categoryStore.fetchCategoryEntity(
                                title: category.title
                            )

                        for tracker in category.trackers {
                            try trackerStore.addTracker(
                                tracker,
                                category: categoryEntity
                            )
                        }
                    }

                    for record in MockTrackerData.completedTrackers {
                        if !recordStore.isRecordExists(
                            id: record.id,
                            on: record.date
                        ) {
                            let trackerEntity =
                                try trackerStore.fetchTrackerEntity(
                                    id: record.id
                                )
                            try recordStore.addRecord(
                                record,
                                for: trackerEntity
                            )
                        }
                    }
                }
            } catch {
                assertionFailure("Failed to seed mock data: \(error)")
            }
        }
    }
#endif
