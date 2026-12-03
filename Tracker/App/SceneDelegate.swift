//
//  SceneDelegate.swift
//  Tracker
//
//  Created by Eduard Ptushko on 22.10.2026.
//

import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)
        self.window = window

        let onboardingLabel = "hasSeenOnboarding"
        let hasSeenOnboarding = UserDefaults.standard.bool(
            forKey: onboardingLabel
        )
        if hasSeenOnboarding {
            window.rootViewController = TabBarController()
        } else {
            let onboardingVC = OnboardingViewController()
            onboardingVC.onFinish = { [weak self] in
                UserDefaults.standard.set(true, forKey: onboardingLabel)

                self?.goToMainScreen()
            }
            window.rootViewController = onboardingVC
        }

        window.makeKeyAndVisible()
    }

    private func goToMainScreen() {
        guard let window else { return }
        let tabBarController = TabBarController()

        UIView.transition(
            with: window,
            duration: 0.3,
            options: .transitionCrossDissolve,
            animations: {
                window.rootViewController = tabBarController
            }
        )
    }
}
