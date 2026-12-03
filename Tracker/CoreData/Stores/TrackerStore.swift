//
//  TrackerStore.swift
//  Tracker
//
//  Created by Eduard Ptushko on 13.11.2026.
//

import CoreData

protocol TrackerStoreDelegate: AnyObject {
    func trackerStoreDidUpdate()
}

final class TrackerStore: NSObject {
    weak var delegate: TrackerStoreDelegate?

    private let context: NSManagedObjectContext

    private lazy var fetchedResultsController: NSFetchedResultsController = {
        let request = TrackerEntity.fetchRequest()
        request.sortDescriptors = [
            NSSortDescriptor(key: #keyPath(TrackerEntity.name), ascending: true)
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
                "Failed to perform initial fetch for TrackerCategoryEntity: \(error)"
            )
        }

        return controller
    }()

    init(context: NSManagedObjectContext) {
        self.context = context
        super.init()
        _ = fetchedResultsController
    }

    convenience override init() {
        self.init(context: CoreDataStack.shared.viewContext)
    }

    func fetchTrackers() -> [Tracker] {
        let entities = fetchedResultsController.fetchedObjects ?? []
        return entities.compactMap { Tracker(from: $0) }
    }

    func fetchTrackerEntity(id: UUID) throws -> TrackerEntity {
        let request = TrackerEntity.fetchRequest()
        request.predicate = NSPredicate(
            format: "%K == %@",
            #keyPath(TrackerEntity.trackerId),
            id as CVarArg
        )
        request.fetchLimit = 1

        guard let entity = try context.fetch(request).first else {
            throw StoreError.entityNotFound
        }
        return entity
    }

    func addTracker(_ tracker: Tracker, category: TrackerCategoryEntity)
        throws
    {
        let trimmedName = try validate(tracker)

        if (try? fetchTrackerEntity(id: tracker.id)) != nil {
            throw StoreError.duplicateTracker
        }

        let entity = TrackerEntity(context: context)
        entity.trackerId = tracker.id
        apply(tracker, trimmedName: trimmedName, to: entity)
        entity.category = category
    }

    func updateTracker(
        with tracker: Tracker,
        category: TrackerCategoryEntity? = nil
    ) throws {
        let trimmedName = try validate(tracker)
        let entity = try fetchTrackerEntity(id: tracker.id)
        apply(tracker, trimmedName: trimmedName, to: entity)
        if let category {
            entity.category = category
        }
    }

    func deleteTracker(id: UUID) throws {
        let entity = try fetchTrackerEntity(id: id)
        context.delete(entity)
    }

    func togglePin(for id: UUID) throws {
        let entity = try fetchTrackerEntity(id: id)
        entity.isPinned.toggle()
    }

    // MARK: - Private Helpers

    private func validate(_ tracker: Tracker) throws -> String {
        let trimmedName = tracker.name.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        guard !trimmedName.isEmpty, !tracker.emoji.isEmpty else {
            throw StoreError.invalidData
        }
        return trimmedName
    }

    private func apply(
        _ tracker: Tracker,
        trimmedName: String,
        to entity: TrackerEntity
    ) {
        entity.name = trimmedName
        entity.emoji = tracker.emoji
        entity.colorHex = UIColorMarshalling.hexString(
            from: tracker.color
        )
        entity.schedule = tracker.schedule as NSObject?
        entity.isPinned = tracker.isPinned
    }
}

extension TrackerStore: NSFetchedResultsControllerDelegate {
    func controllerDidChangeContent(
        _ controller: NSFetchedResultsController<any NSFetchRequestResult>
    ) {
        delegate?.trackerStoreDidUpdate()
    }
}
