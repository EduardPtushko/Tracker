//
//  SceneDelegate.swift
//  Tracker
//
//  Created by Eduard Ptushko on 22.10.2026.
//

import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    private enum Keys {
        static let hasSeenOnboarding = "hasSeenOnboarding"
    }

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = makeInitialViewController()
        window.makeKeyAndVisible()
        self.window = window
    }

    private func makeInitialViewController() -> UIViewController {

        if UserDefaults.standard.bool(
            forKey: Keys.hasSeenOnboarding
        ) {
            return TabBarController()
        }

        let onboardingVC = OnboardingViewController()
        onboardingVC.onFinish = { [weak self] in
            UserDefaults.standard.set(true, forKey: Keys.hasSeenOnboarding)
            self?.goToMainScreen()
        }
        return onboardingVC
    }

    private func goToMainScreen() {
        guard let window else { return }

        UIView.transition(
            with: window,
            duration: 0.3,
            options: .transitionCrossDissolve,
            animations: {
                window.rootViewController = TabBarController()
            }
        )
    }
}
