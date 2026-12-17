//
//  XCTestCase+SnapshotTesting.swift
//  Tracker
//
//  Created by Eduard Ptushko on 16.12.2026.
//

import SnapshotTesting
import XCTest
import UIKit

extension XCTestCase {
    func assertBothThemes(
        for vc: UIViewController,
        on config: ViewImageConfig = .iPhone13,
        record recording: SnapshotTestingConfiguration.Record? = nil,
        file: StaticString = #filePath,
        testName: String = #function,
        line: UInt = #line
    ) {
        assertSnapshot(
            of: vc,
            as: .image(on: config, traits: .init(userInterfaceStyle: .light)),
            named: "light",
            record: recording,
            file: file,
            testName: testName,
            line: line
        )
        assertSnapshot(
            of: vc,
            as: .image(on: config, traits: .init(userInterfaceStyle: .dark)),
            named: "dark",
            record: recording,
            file: file,
            testName: testName,
            line: line
        )
    }
}
