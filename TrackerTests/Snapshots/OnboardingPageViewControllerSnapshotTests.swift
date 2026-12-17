//
//  OnboardingPageViewControllerSnapshotTests.swift
//  TrackerTests
//
//  Created by Eduard Ptushko on 15.12.2026.
//

import SnapshotTesting
import XCTest

@testable import Tracker

final class OnboardingPageViewControllerSnapshotTests: XCTestCase {

    func testFirstPage() {
        let vc = OnboardingPageViewController(
            onboardingPage: OnboardingPage(
                image: .onboardingFirstPage,
                title: "Отслеживайте только то, что хотите"

            )
        )

        assertBothThemes(for: vc)
    }

    func testSecondPage() {
        let vc = OnboardingPageViewController(
            onboardingPage: OnboardingPage(
                image: .onboardingSecondPage,
                title: "Даже если это не литры воды и йога"
            )
        )

        assertBothThemes(for: vc)
    }

}
