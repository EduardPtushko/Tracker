//
//  StatisticsViewControllerSnapshotTests.swift
//  TrackerTests
//
//  Created by Eduard Ptushko on 15.12.2026.
//

import SnapshotTesting
import XCTest

@testable import Tracker

final class StatisticsViewControllerSnapshotTests: XCTestCase {

    func testEmptyState() {
        let sut = makeSUT(dataStore: TrackerDataStore.emptyPreview)
        assertBothThemes(for: sut)
    }

    func testPopulatedState() {
        let sut = makeSUT(dataStore: TrackerDataStore.preview)
        assertBothThemes(for: sut)
    }

    // MARK: - Helpers

    private func makeSUT(dataStore: any TrackerDataStoreProtocol)
        -> UIViewController
    {
        let viewModel = StatisticsViewModel(dataStore: dataStore)
        let statisticsVC = StatisticsViewController(viewModel: viewModel)
        return UINavigationController(rootViewController: statisticsVC)
    }

}
