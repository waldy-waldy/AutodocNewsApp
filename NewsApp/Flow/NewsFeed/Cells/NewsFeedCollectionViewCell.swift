//
//  NewsFeedCollectionViewCell.swift
//  NewsApp
//
//  Created by neoviso on 24.08.26.
//

import UIKit
import Foundation

class NewsFeedCollectionViewCell: UICollectionViewCell {
    
    private lazy var containerView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 10
        view.backgroundColor = UIColor(named: "SecondaryColor")
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        label.textColor = UIColor(named: "TitleTextColor")
        label.font = UIFont(name: "TTRoundsNeueTrlCnd-Bd", size: 18)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var descriptionContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var descriptionLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        label.textColor = UIColor(named: "DescriptionTextColor")
        label.font = UIFont(name: "TTRoundsNeueTrlCnd-Rg", size: 16)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "photo")
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 10
        imageView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    static let reuseIdentifier = "NewsFeedCollectionViewCell"
    private var imageTask: Task<Void, Never>?
    
    private var descriptionMinHeightConstraint: NSLayoutConstraint?
    private var descriptionLabelBottomConstraint: NSLayoutConstraint?
    
    private let imageSize: CGSize = {
        let width = UIScreen.main.bounds.width - 32
        return CGSize(width: width, height: width * 9.0 / 16.0)
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        clipsToBounds = false
        contentView.backgroundColor = UIColor(named: "PrimaryColor")
        contentView.clipsToBounds = false
        
        setupViews()
        setupConstraints()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setupViews() {
        contentView.addSubview(containerView)
        
        containerView.addSubview(imageView)
        containerView.addSubview(titleLabel)
        containerView.addSubview(descriptionContainer)
        
        descriptionContainer.addSubview(descriptionLabel)
    }
    
    func setupConstraints() {
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 10),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -10),
            
            imageView.topAnchor.constraint(equalTo: containerView.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            imageView.heightAnchor.constraint(equalTo: imageView.widthAnchor, multiplier: 9.0 / 16.0),
            
            titleLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 8),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 10),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -10),
            
            descriptionContainer.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
            descriptionContainer.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 10),
            descriptionContainer.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -10),
            descriptionContainer.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -10),

            descriptionLabel.topAnchor.constraint(equalTo: descriptionContainer.topAnchor),
            descriptionLabel.leadingAnchor.constraint(equalTo: descriptionContainer.leadingAnchor),
            descriptionLabel.trailingAnchor.constraint(equalTo: descriptionContainer.trailingAnchor)
        ])
        let bottom = descriptionLabel.bottomAnchor.constraint(equalTo: descriptionContainer.bottomAnchor)
        bottom.isActive = true
        descriptionLabelBottomConstraint = bottom

        let height = descriptionContainer.heightAnchor.constraint(equalToConstant: 0)
        height.isActive = false
        descriptionMinHeightConstraint = height
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        containerView.layer.shadowPath = UIBezierPath(
            roundedRect: containerView.bounds,
            cornerRadius: containerView.layer.cornerRadius
        ).cgPath
    }
    
    func configure(
        imageURL: String? = nil,
        titleText: String,
        descriptionText: String,
        isRegular: Bool? = nil
    ) {
        imageView.image = UIImage(systemName: "photo")
        titleLabel.text = titleText
        descriptionLabel.text = descriptionText
        let isPad = isRegular ?? (traitCollection.horizontalSizeClass == .regular)
        descriptionLabel.numberOfLines = isPad ? 2 : 0
        descriptionLabel.lineBreakMode = .byTruncatingTail
        if isPad {
            descriptionLabelBottomConstraint?.isActive = false
            descriptionMinHeightConstraint?.isActive = true
            descriptionMinHeightConstraint?.constant = ceil(descriptionLabel.font.lineHeight * 2)
        } else {
            descriptionMinHeightConstraint?.isActive = false
            descriptionLabelBottomConstraint?.isActive = true
        }

        imageTask?.cancel()
        imageTask = nil
        guard let imageURL, let url = URL(string: imageURL) else { return }
        imageTask = Task { [weak self] in
            guard let self else { return }
            do {
                let image = try await ImageLoader.shared.image(from: url, targetSize: self.imageSize)
                guard !Task.isCancelled else { return }
                await MainActor.run {
                    self.imageView.image = image
                }
            } catch {}
        }
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        imageTask?.cancel()
        imageTask = nil
        imageView.image = UIImage(systemName: "photo")
    }
    
    override func preferredLayoutAttributesFitting(_ layoutAttributes: UICollectionViewLayoutAttributes) -> UICollectionViewLayoutAttributes {
        let attributes = super.preferredLayoutAttributesFitting(layoutAttributes)
        let width = attributes.size.width > 0 ? attributes.size.width : UIScreen.main.bounds.width
        let computedSize = contentView.systemLayoutSizeFitting(
            CGSize(width: width, height: UIView.layoutFittingCompressedSize.height),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )
        attributes.frame.size = CGSize(width: width, height: computedSize.height)
        return attributes
    }
}
