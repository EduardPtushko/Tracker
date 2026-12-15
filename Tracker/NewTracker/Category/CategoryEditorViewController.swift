//
//  CategoryEditorViewController.swift
//  Tracker
//
//  Created by Eduard Ptushko on 26.11.2026.
//

import UIKit

final class CategoryEditorViewController: UIViewController {

    private enum Layout {
        static let inputTopSpacing: CGFloat = 24
        static let inputHorizontalInset: CGFloat = 16
        static let buttonHorizontalInset: CGFloat = 20
        static let buttonBottomSpacing: CGFloat = 16
    }

    // MARK: - Callbacks

    var didTapReadyButton: ((String) throws -> Void)?

    // MARK: - UI Elements

    private lazy var nameInputView = TrackerNameInputView(
        placeholder: isEditingMode
            ? L10n.Category.editPlaceholder : L10n.Category.newPlaceholder
    )
    private let readyButton = TrackerButton(title: L10n.Common.done)

    // MARK: - Properties

    private var initialText: String?
    private var currentText: String
    private var isEditingMode: Bool { initialText != nil }

    private var trimmedText: String {
        currentText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: - Init

    init(text: String? = nil) {
        self.initialText = text
        self.currentText = text ?? ""
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        setupConstraints()
        setupBindings()
        setupKeyboardDismissal()
    }

    // MARK: - Private Methods

    private func setupBindings() {
        nameInputView.onTextChanged = { [weak self] text in
            guard let self else { return }
            self.currentText = text
            self.readyButton.isEnabled = !self.trimmedText.isEmpty
        }

        readyButton.addAction(
            UIAction { [weak self] _ in
                guard let self, let save = self.didTapReadyButton else {
                    return
                }
                let text = self.trimmedText
                guard !text.isEmpty else { return }

                do {
                    try save(text)
                    self.dismiss(animated: true)
                } catch {
                    self.showSaveError(error)
                }
            },
            for: .touchUpInside
        )
    }

    private func showSaveError(_ error: Error) {
        let alert = UIAlertController(
            title: L10n.Common.error,
            message: error.localizedDescription,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: L10n.Common.ok, style: .default))
        present(alert, animated: true)

    }

    private func setupKeyboardDismissal() {
        let tapGesture = UITapGestureRecognizer(
            target: view,
            action: #selector(UIView.endEditing)
        )
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }

    private func setupView() {
        title = isEditingMode ? L10n.Category.editTitle : L10n.Category.newTitle
        view.backgroundColor = .systemBackground
        readyButton.isEnabled = !trimmedText.isEmpty
        view.addSubviews([nameInputView, readyButton])

        guard let initialText else { return }
        nameInputView.setText(initialText)
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            nameInputView.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor,
                constant: Layout.inputTopSpacing
            ),
            nameInputView.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: Layout.inputHorizontalInset
            ),
            nameInputView.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -Layout.inputHorizontalInset
            ),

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

#Preview("New Category") {
    UINavigationController(rootViewController: CategoryEditorViewController())
}

#Preview("Edit Category") {
    UINavigationController(
        rootViewController: CategoryEditorViewController(text: "Sport")
    )
}
