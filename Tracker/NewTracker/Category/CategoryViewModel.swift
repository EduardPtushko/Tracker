//
//  CategoryViewModel.swift
//  Tracker
//
//  Created by Eduard Ptushko on 26.11.2026.
//

import Foundation

typealias Binding<T> = (T) -> Void

final class CategoryViewModel {

    // MARK: - Bindings

    var onCategoryStateChanged: Binding<[String]>?
    var onCategorySelected: Binding<String>?
    var onError: Binding<String>?

    // MARK: - Properties

    private let trackerStore: TrackerDataStoreProtocol

    private(set) var categories: [String] = [] {
        didSet {
            onCategoryStateChanged?(categories)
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
        self.trackerStore.delegate = self
        fetchCategories()
    }

    // MARK: - Public Methods

    func fetchCategories() {
        categories = trackerStore.fetchCategories().map { $0.title }
    }

    func addCategory(for category: String) {
        do {
            try trackerStore.addCategory(title: category)
        } catch StoreError.duplicateRecord {
            onError?("Такая категория уже существует")
        } catch StoreError.invalidData {
            onError?("Название категории не может быть пустым")
        } catch {
            onError?(error.localizedDescription)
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
}

// MARK: - TrackerDataStoreDelegate

extension CategoryViewModel: TrackerDataStoreDelegate {
    func trackerDataStoreDidUpdate() {
        fetchCategories()
    }
}
