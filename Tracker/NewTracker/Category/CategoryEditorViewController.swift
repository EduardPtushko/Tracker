//
//  NewCategoryViewController.swift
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

    var didTapReadyButton: ((String) -> Void)?

    // MARK: - UI Elements

    private lazy var nameInputView = TrackerNameInputView(
        placeholder: isTextSet
            ? "Редактировать категории" : "Введите название категории"
    )
    private let readyButton = TrackerButton(title: "Готово")

    // MARK: - Properties

    private var text: String?
    private var isTextSet: Bool { text != nil }

    // MARK: - Init

    init(text: String? = nil) {
        self.text = text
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
            self?.text = text
            if !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                self?.readyButton.isEnabled = true
            } else {
                self?.readyButton.isEnabled = false
            }
        }

        readyButton.addAction(
            UIAction { [weak self] _ in
                guard let self, let text else { return }
                self.didTapReadyButton?(text)
                self.dismiss(animated: true)
            },
            for: .touchUpInside
        )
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
        title = isTextSet ? "Редактирование категории" : "Новая категория"
        view.backgroundColor = .systemBackground
        readyButton.isEnabled = isTextSet ? true : false
        view.addSubviews([nameInputView, readyButton])

        guard let text else { return }
        nameInputView.setText(text)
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
