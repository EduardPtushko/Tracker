//
//  ConfigureTrackerViewControllerSnapshotTests.swift
//  TrackerTests
//
//  Created by Eduard Ptushko on 15.12.2026.
//

import SnapshotTesting
import XCTest

@testable import Tracker

final class ConfigureTrackerViewControllerSnapshotTests: XCTestCase {

    func testCreateHabit() {
        let sut = makeSUT(mode: .create(.habit))
        assertBothThemes(for: sut)
    }

    func testCreateIrregularEvent() {
        let sut = makeSUT(mode: .create(.irregular))
        assertBothThemes(for: sut)
    }

    func testEditHabit() {
        let sut = makeSUT(
            mode: .edit(
                tracker: MockTrackerData.pinnedTracker,
                category: MockTrackerData.defaultCategory,
                countOfDays: 2
            )
        )
        assertBothThemes(for: sut)
    }

    func testEditIrregularEvent() {
        let sut = makeSUT(
            mode: .edit(
                tracker: MockTrackerData.irregularTracker,
                category: MockTrackerData.defaultCategory,
                countOfDays: 1
            )
        )
        assertBothThemes(for: sut)
    }

    // MARK: - Helpers

    private func makeSUT(
        mode: ConfigureTrackerMode
    ) -> UIViewController {
        let vc = ConfigureTrackerViewController(
            dataStore: TrackerDataStore.preview,
            mode: mode
        )
        return UINavigationController(
            rootViewController: vc
        )
    }
}
