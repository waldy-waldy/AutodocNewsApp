//
//  ErrorView.swift
//  NewsApp
//
//  Created by neoviso on 25.08.26.
//

import UIKit

final class ErrorView: UIView {

    private var onRetry: (() -> Void)?
    private var onClose: (() -> Void)?

    private let backgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.45)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let alertView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(named: "PrimaryColor")
        view.layer.cornerRadius = 10
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        label.textAlignment = .center
        label.textColor = UIColor(named: "TitleTextColor")
        label.font = UIFont(name: "TTRoundsNeueTrlCnd-Bd", size: 18)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let messageLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        label.textAlignment = .center
        label.textColor = UIColor(named: "DescriptionTextColor")
        label.font = UIFont(name: "TTRoundsNeueTrlCnd-Rg", size: 16)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let retryButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitleColor(UIColor(named: "SecondaryColor"), for: .normal)
        button.backgroundColor = UIColor(named: "TitleTextColor")
        button.titleLabel?.font = UIFont(name: "TTRoundsNeueTrlCnd-Bd", size: 16)
        button.layer.cornerRadius = 8
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let closeButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitleColor(UIColor(named: "SecondaryColor"), for: .normal)
        button.backgroundColor = UIColor(named: "TitleTextColor")
        button.titleLabel?.font = UIFont(name: "TTRoundsNeueTrlCnd-Rg", size: 16)
        button.layer.cornerRadius = 8
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        translatesAutoresizingMaskIntoConstraints = false
        retryButton.addTarget(self, action: #selector(retryTapped), for: .touchUpInside)
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)

        addSubview(backgroundView)
        addSubview(alertView)
        alertView.addSubview(titleLabel)
        alertView.addSubview(messageLabel)
        alertView.addSubview(retryButton)
        alertView.addSubview(closeButton)

        NSLayoutConstraint.activate([
            backgroundView.topAnchor.constraint(equalTo: topAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: bottomAnchor),
            backgroundView.leadingAnchor.constraint(equalTo: leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: trailingAnchor),

            alertView.centerXAnchor.constraint(equalTo: centerXAnchor),
            alertView.centerYAnchor.constraint(equalTo: centerYAnchor),
            alertView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            alertView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),

            titleLabel.topAnchor.constraint(equalTo: alertView.topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: alertView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: alertView.trailingAnchor, constant: -16),

            messageLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            messageLabel.leadingAnchor.constraint(equalTo: alertView.leadingAnchor, constant: 16),
            messageLabel.trailingAnchor.constraint(equalTo: alertView.trailingAnchor, constant: -16),

            retryButton.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: 20),
            retryButton.leadingAnchor.constraint(equalTo: alertView.leadingAnchor, constant: 16),
            retryButton.trailingAnchor.constraint(equalTo: alertView.trailingAnchor, constant: -16),
            retryButton.heightAnchor.constraint(equalToConstant: 44),

            closeButton.topAnchor.constraint(equalTo: retryButton.bottomAnchor, constant: 4),
            closeButton.leadingAnchor.constraint(equalTo: alertView.leadingAnchor, constant: 16),
            closeButton.trailingAnchor.constraint(equalTo: alertView.trailingAnchor, constant: -16),
            closeButton.bottomAnchor.constraint(equalTo: alertView.bottomAnchor, constant: -12),
            closeButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    static func show(
        on parent: UIView,
        title: String,
        message: String,
        retryTitle: String = "Повторить",
        closeTitle: String = "Закрыть",
        onRetry: @escaping () -> Void,
        onClose: (() -> Void)? = nil
    ) {
        parent.subviews.compactMap { $0 as? ErrorView }.forEach { $0.removeFromSuperview() }

        let alert = ErrorView()
        alert.titleLabel.text = title
        alert.messageLabel.text = message
        alert.retryButton.setTitle(retryTitle, for: .normal)
        alert.closeButton.setTitle(closeTitle, for: .normal)
        alert.onRetry = onRetry
        alert.onClose = onClose
        parent.addSubview(alert)

        NSLayoutConstraint.activate([
            alert.topAnchor.constraint(equalTo: parent.topAnchor),
            alert.bottomAnchor.constraint(equalTo: parent.bottomAnchor),
            alert.leadingAnchor.constraint(equalTo: parent.leadingAnchor),
            alert.trailingAnchor.constraint(equalTo: parent.trailingAnchor)
        ])
    }

    @objc private func retryTapped() {
        let retry = onRetry
        removeFromSuperview()
        retry?()
    }

    @objc private func closeTapped() {
        let close = onClose
        removeFromSuperview()
        close?()
    }
}
