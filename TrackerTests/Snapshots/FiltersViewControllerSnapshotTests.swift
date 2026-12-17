//
//  FiltersViewControllerSnapshotTests.swift
//  TrackerTests
//
//  Created by Eduard Ptushko on 15.12.2026.
//

import SnapshotTesting
import XCTest

@testable import Tracker

final class FiltersViewControllerSnapshotTests: XCTestCase {

    func testDefault() {
        let sut = makeSUT(selectedFilter: .allTrackers)
        assertBothThemes(for: sut)
    }

    func testActiveSelection() {
        let sut = makeSUT(selectedFilter: .endedTrackers)
        assertBothThemes(for: sut)
    }

    // MARK: - Helpers

    private func makeSUT(selectedFilter: Filter) -> UIViewController {
        let viewModel = FiltersViewModel(selectedFilter: selectedFilter)
        let vc = FiltersViewController(viewModel: viewModel)
        return UINavigationController(rootViewController: vc)
    }

}
