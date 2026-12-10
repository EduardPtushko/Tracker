//
//  UIView+Ext.swift
//  Alphabet
//
//  Created by Eduard Ptushko on 27.10.2026.
//

import UIKit

extension UIView {
    func addSubviews(_ subviews: [UIView]) {
        subviews.forEach { addSubview($0) }
    }
}

extension UIView {
    @discardableResult func edgesToSuperview(insets: UIEdgeInsets = .zero)
        -> Self
    {
        guard let superview = superview else {
            fatalError("View is not in hierarchy")
        }
        translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            topAnchor.constraint(
                equalTo: superview.topAnchor,
                constant: insets.top
            ),
            leftAnchor.constraint(
                equalTo: superview.leftAnchor,
                constant: insets.left
            ),
            rightAnchor.constraint(
                equalTo: superview.rightAnchor,
                constant: -insets.right
            ),
            bottomAnchor.constraint(
                equalTo: superview.bottomAnchor,
                constant: -insets.bottom
            ),
        ])
        return self
    }
}
