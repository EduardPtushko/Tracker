//
//  TrackerViewControllerSnapshotTests.swift
//  TrackerTests
//
//  Created by Eduard Ptushko on 15.12.2026.
//

import SnapshotTesting
import XCTest

@testable import Tracker

final class TrackerViewControllerSnapshotTests: XCTestCase {

    func testEmptyStateWithNoTrackers() {
        let sut = makeSUT(dataStore: TrackerDataStore.emptyPreview)
        assertBothThemes(for: sut)
    }

    func testEmptyStateWithNoMatchingFilterResults() {
        let sut = makeSUT(
            dataStore: TrackerDataStore.preview,
            filter: .endedTrackers
        )
        assertBothThemes(for: sut)
    }

    func testPopulatedStateWithAllTrackers() {
        let sut = makeSUT(
            dataStore: TrackerDataStore.preview,
            filter: .allTrackers
        )

        assertBothThemes(for: sut)
    }

    func testPopulatedStateWithUnendedTrackers() {
        let sut = makeSUT(
            dataStore: TrackerDataStore.preview,
            filter: .notEndedTrackers
        )
        assertBothThemes(for: sut)
    }

    // MARK: - Helpers

    private func makeSUT(
        dataStore: any TrackerDataStoreProtocol,
        filter: Filter = .allTrackers
    ) -> UIViewController {

        let vc = TrackersViewController(
            viewModel: TrackersViewModel(
                dataStore: dataStore,
                filterStorage: MockFilterStorage(initialFilter: filter)
            )
        )
        let navVC = UINavigationController(rootViewController: vc)
        navVC.navigationBar.prefersLargeTitles = true
        return navVC
    }

}
