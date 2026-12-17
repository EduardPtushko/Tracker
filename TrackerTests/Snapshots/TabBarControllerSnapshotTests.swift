//
//  TabBarControllerSnapshotTests.swift
//  TrackerTests
//
//  Created by Eduard Ptushko on 15.12.2026.
//

import SnapshotTesting
import XCTest

@testable import Tracker

final class TabBarControllerSnapshotTests: XCTestCase {

    func testTrackersTabWithEmptyState() {
        let sut = makeSUT(dataStore: TrackerDataStore.emptyPreview)
        assertBothThemes(for: sut)
    }

    func testTrackersTabWithPopulatedState() {
        let sut = makeSUT(dataStore: TrackerDataStore.preview)
        assertBothThemes(for: sut)
    }

    func testStatisticsTabWithEmptyState() {
        let sut = makeSUT(
            dataStore: TrackerDataStore.emptyPreview,
            selectedIndex: 1
        )
        assertBothThemes(for: sut)
    }

    func testStatisticsTabWithPopulatedState() {
        let sut = makeSUT(dataStore: TrackerDataStore.preview, selectedIndex: 1)
        assertBothThemes(for: sut)
    }

    // MARK: - Helpers

    private func makeSUT(
        dataStore: any TrackerDataStoreProtocol,
        selectedIndex: Int = 0
    ) -> UIViewController {
        let tabBarController = TabBarController(dataStore: dataStore)
        tabBarController.selectedIndex = selectedIndex
        return tabBarController
    }

}
