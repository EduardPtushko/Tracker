//
//  CategoryViewModel.swift
//  Tracker
//
//  Created by Eduard Ptushko on 26.11.2026.
//

import Foundation

typealias Binding<T> = (T) -> Void

enum CategoryListUpdate {
    case reload
    case delete(row: Int)
    case insert(row: Int)
}

final class CategoryViewModel {

    // MARK: - Bindings

    var onCategoryStateChanged: Binding<CategoryListUpdate>?
    var onCategorySelected: Binding<String>?
    var onError: Binding<String>?

    // MARK: - Properties
    private var storeObserver: NSObjectProtocol?
    private let trackerStore: TrackerDataStoreProtocol

    private(set) var categories: [String] = [] {
        didSet {
            let update = calculateUpdate(from: oldValue, to: categories)
            onCategoryStateChanged?(update)
        }
    }
    private(set) var selectedCategory: String?

    // MARK: - Init

    init(
        trackerStore: TrackerDataStoreProtocol = TrackerDataStore(),
        selectedCategory: String? = nil
    ) {
        self.trackerStore = trackerStore
        self.selectedCategory = selectedCategory
        observeStore()
    }

    deinit {
        if let storeObserver {
            NotificationCenter.default.removeObserver(storeObserver)
        }
    }

    // MARK: - Public Methods

    func viewDidLoad() {
        fetchCategories()
    }

    func fetchCategories() {
        categories = trackerStore.fetchCategories().map { $0.title }
    }

    func addCategory(for category: String) throws {
        let trimmedTitle = category.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        try trackerStore.addCategory(title: trimmedTitle)
    }

    func deleteCategory(for title: String) {
        do {
            try trackerStore.deleteCategory(title: title)
            if selectedCategory == title {
                selectedCategory = nil
            }
        } catch {
            onError?(error.localizedDescription)
        }
    }

    func updateCategory(oldTitle: String, newTitle: String) throws {
        let trimmedTitle = newTitle.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        guard trimmedTitle != oldTitle else { return }

        try trackerStore.updateCategory(
            oldTitle: oldTitle,
            newTitle: trimmedTitle
        )
        if selectedCategory == oldTitle {
            selectedCategory = trimmedTitle
            onCategoryStateChanged?(.reload)
        }

    }

    func isCategorySelected(at index: Int) -> Bool {
        guard categories.indices.contains(index) else { return false }
        return categories[index] == selectedCategory
    }

    func selectCategory(at index: Int) {
        guard categories.indices.contains(index) else { return }
        let chosenCategory = categories[index]
        selectedCategory = chosenCategory
        onCategorySelected?(chosenCategory)
    }

    // MARK: - Private Helpers

    private func observeStore() {
        storeObserver = NotificationCenter.default.addObserver(
            forName: .trackerDataStoreDidUpdate,
            object: trackerStore,
            queue: .main,
            using: { [weak self] _ in
                self?.fetchCategories()
            }
        )
    }

    private func calculateUpdate(from old: [String], to new: [String])
        -> CategoryListUpdate
    {
        let diff = new.difference(from: old)

        if diff.removals.count == 1, diff.insertions.isEmpty,
            case .remove(let offset, _, _) = diff.removals.first
        {
            return .delete(row: offset)
        }

        if diff.insertions.count == 1, diff.removals.isEmpty,
            case .insert(let offset, _, _) = diff.insertions.first
        {
            return .insert(row: offset)
        }

        return .reload
    }
}
