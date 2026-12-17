//
//  ScheduleViewControllerSnapshotTests.swift
//  TrackerTests
//
//  Created by Eduard Ptushko on 15.12.2026.
//

import SnapshotTesting
import XCTest

@testable import Tracker

final class ScheduleViewControllerSnapshotTests: XCTestCase {

    func testScheduleWithNoSelectedDays() {
        let sut = makeSUT(scheduledDays: [])

        assertBothThemes(for: sut)
    }

    func testScheduleWithSelectedDays() {
        let sut = makeSUT(scheduledDays: [.monday, .friday])
        assertBothThemes(for: sut)
    }

    func testScheduleWithAllSelectedDays() {
        let sut = makeSUT(scheduledDays: Set(WeekDay.allCases))

        assertBothThemes(for: sut)
    }

    // MARK: - Helpers

    private func makeSUT(
        scheduledDays: Set<WeekDay> = []
    ) -> UIViewController {
        let vc = ScheduleViewController(scheduledDays: scheduledDays)
        return UINavigationController(rootViewController: vc)
    }

}
