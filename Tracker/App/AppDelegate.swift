//
//  AppDelegate.swift
//  Tracker
//
//  Created by Eduard Ptushko on 22.10.2026.
//

import AppMetricaCore
import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication
            .LaunchOptionsKey: Any]?
    ) -> Bool {
        if let configuration = AppMetricaConfiguration(
            apiKey: Secrets.appMetricaAPIKey
        ) {
            AppMetrica.activate(with: configuration)
        }
        return true
    }

    // MARK: UISceneSession Lifecycle

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        UISceneConfiguration(
            name: "Default Configuration",
            sessionRole: connectingSceneSession.role
        )
    }

}
