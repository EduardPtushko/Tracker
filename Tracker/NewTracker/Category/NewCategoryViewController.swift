//
//  NewCategoryViewController.swift
//  Tracker
//
//  Created by Eduard Ptushko on 26.11.2026.
//

import UIKit

final class NewCategoryViewController: UIViewController {
    
    private enum Layout {
        static let inputTopSpacing: CGFloat = 24
        static let inputHorizontalInset: CGFloat = 16
        static let buttonHorizontalInset: CGFloat = 20
        static let buttonBottomSpacing: CGFloat = 16
    }
    
    // MARK: - Callbacks
    
    var didAddNewCategory: ((String) -> Void)?
    
    // MARK: - UI Elements
    
    private let nameInputView = TrackerNameInputView(placeholder: "Введите название категории")
    private let readyButton = TrackerButton(title: "Готово")
    private var text: String = ""

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        setupConstraints()
        setupBindings()
    }
    
    // MARK: - Private Methods
    
    private func setupBindings() {
        nameInputView.onTextChanged = { [weak self] text in
            self?.text = text
            if !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                self?.readyButton.isEnabled = true
            } else {
                self?.readyButton.isEnabled = false
            }
        }
        
        readyButton.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.didAddNewCategory?(self.text)
            self.dismiss(animated: true)
        }, for: .touchUpInside)
    }

    private func setupView() {
        title = "Новая категория"
        view.backgroundColor = .systemBackground
        readyButton.isEnabled = false
        view.addSubviews([nameInputView, readyButton])
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            nameInputView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: Layout.inputTopSpacing),
            nameInputView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Layout.inputHorizontalInset),
            nameInputView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Layout.inputHorizontalInset),
            
            readyButton.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: Layout.buttonHorizontalInset
            ),
            readyButton.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -Layout.buttonHorizontalInset
            ),
            readyButton.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor,
                constant: -Layout.buttonBottomSpacing
            ),
        ])
    }
}

// MARK: - Preview

#Preview {
   UINavigationController(rootViewController: NewCategoryViewController())
}
