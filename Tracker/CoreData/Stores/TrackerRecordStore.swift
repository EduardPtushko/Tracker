//
//  TrackerRecordStore.swift
//  Tracker
//
//  Created by Eduard Ptushko on 13.11.2026.
//

import CoreData

protocol TrackerRecordStoreDelegate: AnyObject {
    func trackerRecordStoreDidUpdate()
}

final class TrackerRecordStore: NSObject {
    weak var delegate: TrackerRecordStoreDelegate?

    private let calendar = Calendar.current
    private let context: NSManagedObjectContext

    private lazy var fetchedResultsController:
        NSFetchedResultsController<TrackerRecordEntity> = {
            let request = TrackerRecordEntity.fetchRequest()
            request.sortDescriptors = [
                NSSortDescriptor(
                    key: #keyPath(TrackerRecordEntity.date),
                    ascending: false
                )
            ]

            let controller = NSFetchedResultsController(
                fetchRequest: request,
                managedObjectContext: context,
                sectionNameKeyPath: nil,
                cacheName: nil
            )
            controller.delegate = self

            do {
                try controller.performFetch()
            } catch {
                assertionFailure(
                    "Failed to perform initial fetch for TrackerRecordEntity: \(error)"
                )
            }

            return controller
        }()

    init(context: NSManagedObjectContext = CoreDataStack.shared.viewContext) {
        self.context = context
        super.init()
        _ = fetchedResultsController
    }

    func fetchRecords() -> [TrackerRecord] {
        let entities = fetchedResultsController.fetchedObjects ?? []
        return entities.compactMap { TrackerRecord(from: $0) }
    }

    func addRecord(_ record: TrackerRecord, for trackerEntity: TrackerEntity)
        throws
    {
        let normalisedDate = calendar.startOfDay(for: record.date)

        if try fetchRecordEntity(id: record.id, normalisedDate: normalisedDate)
            != nil
        {
            throw StoreError.duplicateRecord
        }

        let recordEntity = TrackerRecordEntity(context: context)
        recordEntity.date = normalisedDate
        recordEntity.trackerId = record.id
        recordEntity.tracker = trackerEntity
    }

    func deleteRecord(_ record: TrackerRecord) throws {
        let normalisedDate = calendar.startOfDay(for: record.date)
        guard
            let fetchedRecord = try fetchRecordEntity(
                id: record.id,
                normalisedDate: normalisedDate
            )
        else {
            throw StoreError.entityNotFound
        }
        context.delete(fetchedRecord)
    }

    func isRecordExists(id: UUID, on date: Date) -> Bool {
        let normalisedDate = calendar.startOfDay(for: date)
        return (try? fetchRecordEntity(id: id, normalisedDate: normalisedDate))
            != nil
    }

    private func fetchRecordEntity(id: UUID, normalisedDate: Date) throws
        -> TrackerRecordEntity?
    {
        guard
            let nextDay = calendar.date(
                byAdding: .day,
                value: 1,
                to: normalisedDate
            )
        else {
            return nil
        }
        let request = TrackerRecordEntity.fetchRequest()
        request.predicate = NSPredicate(
            format: "%K == %@ AND %K >= %@ AND %K < %@",
            #keyPath(TrackerRecordEntity.trackerId),
            id as CVarArg,
            #keyPath(TrackerRecordEntity.date),
            normalisedDate as NSDate,
            #keyPath(TrackerRecordEntity.date),
            nextDay as NSDate
        )
        request.fetchLimit = 1
        return try context.fetch(request).first
    }

    func completedDaysCount(for trackerId: UUID) -> Int {
        let request = TrackerRecordEntity.fetchRequest()
        request.predicate = NSPredicate(
            format: "%K == %@",
            #keyPath(TrackerRecordEntity.trackerId),
            trackerId as CVarArg
        )

        do {
            return try context.count(for: request)
        } catch {
            assertionFailure(
                "Failed to count records for tracker \(trackerId): \(error)"
            )
            return 0
        }
    }

}
// MARK: - NSFetchedResultsControllerDelegate

extension TrackerRecordStore: NSFetchedResultsControllerDelegate {
    func controllerDidChangeContent(
        _ controller: NSFetchedResultsController<any NSFetchRequestResult>
    ) {
        delegate?.trackerRecordStoreDidUpdate()
    }
}
