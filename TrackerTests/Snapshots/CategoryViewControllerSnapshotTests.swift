//
//  CategoryViewControllerSnapshotTests.swift
//  TrackerTests
//
//  Created by Eduard Ptushko on 15.12.2026.
//

import SnapshotTesting
import XCTest

@testable import Tracker

final class CategoryViewControllerSnapshotTests: XCTestCase {

    func testCategoryEmpty() {
        let sut = makeSUT(dataStore: TrackerDataStore.emptyPreview)
        assertBothThemes(for: sut)
    }

    func testCategorySelected() {
        let sut = makeSUT(
            dataStore: TrackerDataStore.preview,
            selectedCategory: "Learning"
        )
        assertBothThemes(for: sut)
    }

    func testCategoryUnselected() {
        let sut = makeSUT(
            dataStore: TrackerDataStore.preview,
            selectedCategory: nil
        )
        assertBothThemes(for: sut)
    }

    // MARK: - Helpers

    private func makeSUT(
        dataStore: any TrackerDataStoreProtocol,
        selectedCategory: String? = nil
    ) -> UIViewController {

        let categoryViewModel = CategoryViewModel(
            trackerStore: dataStore,
            selectedCategory: selectedCategory
        )

        return UINavigationController(
            rootViewController: CategoryViewController(
                viewModel: categoryViewModel
            )
        )
    }

}
