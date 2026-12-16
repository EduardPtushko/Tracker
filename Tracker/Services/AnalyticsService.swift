//
//  AnalyticsService.swift
//  Tracker
//
//  Created by Eduard Ptushko on 16.12.2026.
//

import AppMetricaCore
import Foundation
import OSLog

extension Logger {
    private static var subsystem =
        Bundle.main.bundleIdentifier ?? "com.Tracker.app"
    static let analytics = Logger(subsystem: subsystem, category: "analytics")
}

enum AnalyticsScreen: String {
    case main = "Main"
}

enum AnalyticsEvent: String {
    case open
    case close
    case click
}

enum AnalyticsItem: String {
    case addTrack = "add_track"
    case track
    case filter
    case edit
    case delete
}

protocol AnalyticsServiceProtocol {
    func report(
        event: AnalyticsEvent,
        screen: AnalyticsScreen,
        item: AnalyticsItem?
    )
}

extension AnalyticsServiceProtocol {
    func report(event: AnalyticsEvent, screen: AnalyticsScreen) {
        report(event: event, screen: screen, item: nil)
    }
}

final class AnalyticsService: AnalyticsServiceProtocol {
    static let shared = AnalyticsService()

    private init() {}

    func report(
        event: AnalyticsEvent,
        screen: AnalyticsScreen,
        item: AnalyticsItem?
    ) {
        var params: [AnyHashable: Any] = [
            "event": event.rawValue,
            "screen": screen.rawValue,
        ]

        if let item {
            params["item"] = item.rawValue
        }
        AppMetrica.reportEvent(name: "ui_event", parameters: params) { error in
            Logger.analytics.error(
                "AppMetrica error: \(error.localizedDescription, privacy: .public)"
            )
        }

        Logger.analytics.info(
            "Analytics event: \(String(describing: params), privacy: .public)"
        )
    }
}
