//
//  NewsFeedViewController.swift
//  NewsApp
//
//  Created by neoviso on 20.08.26.
//

import UIKit
import Combine

class NewsFeedViewController: UIViewController {
    
    enum Section {
        case main
    }
    
    typealias DataSource = UICollectionViewDiffableDataSource<Section, NewsModel>
    typealias Snapshot = NSDiffableDataSourceSnapshot<Section, NewsModel>
            
    private lazy var searchBar: UISearchBar = {
        let search = UISearchBar()
        search.placeholder = "Поиск..."
        search.delegate = self
        search.backgroundImage = UIImage()
        search.translatesAutoresizingMaskIntoConstraints = false
        return search
    }()
    
    private lazy var collectionView: UICollectionView = {
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: makeLayout())
        collectionView.backgroundColor = UIColor(named: "PrimaryColor")
        collectionView.delegate = self
        collectionView.prefetchDataSource = self
        collectionView.register(NewsFeedCollectionViewCell.self, forCellWithReuseIdentifier: "NewsFeedCollectionViewCell")
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        return collectionView
    }()
    
    private lazy var loaderImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "Loader"))
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let viewModel: NewsFeedViewModel
    private var cancellables = Set<AnyCancellable>()
    private var searchBarLeadingConstraint: NSLayoutConstraint?
    private var searchBarTrailingConstraint: NSLayoutConstraint?
        
    private lazy var dataSource: DataSource = {
        let dataSource = DataSource(collectionView: collectionView) { [weak self] collectionView, indexPath, news in
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: NewsFeedCollectionViewCell.reuseIdentifier,
                for: indexPath
            ) as? NewsFeedCollectionViewCell else {
                return UICollectionViewCell()
            }
            cell.configure(
                imageURL: news.titleImageUrl,
                titleText: news.title,
                descriptionText: news.description ?? ""
            )
            return cell
        }
        return dataSource
    }()
    
 
    init(viewModel: NewsFeedViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupNavBar()
        updateSearchBarLayout()
        viewModel.$news
            .receive(on: DispatchQueue.main)
            .sink { [weak self] news in
                self?.applySnapshot(news)
            }
            .store(in: &cancellables)
        viewModel.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                self?.setLoaderHidden(!isLoading || !(self?.viewModel.news.isEmpty ?? true))
            }
            .store(in: &cancellables)
        viewModel.$errorMessage
            .compactMap { $0 }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] message in
                guard let self else { return }
                ErrorView.show(
                    on: self.view,
                    title: "Ошибка",
                    message: message
                ) { [weak self] in
                    self?.viewModel.loadNews()
                }
            }
            .store(in: &cancellables)
        viewModel.loadNews()
    }
    
    private func updateSearchBarLayout() {
        let inset: CGFloat = traitCollection.horizontalSizeClass == .regular ? 16 : 0
        searchBarLeadingConstraint?.constant = inset
        searchBarTrailingConstraint?.constant = -inset
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if previousTraitCollection?.horizontalSizeClass != traitCollection.horizontalSizeClass {
            updateSearchBarLayout()
        }
    }
    
    private func setupNavBar() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(named: "PrimaryColor")
        appearance.shadowColor = .clear

        let navBar = navigationController?.navigationBar
        navBar?.standardAppearance = appearance
        navBar?.scrollEdgeAppearance = appearance
        navBar?.compactAppearance = appearance
        
        let logoView = UIImageView(image: UIImage(named: "NavBarIcon"))
        logoView.contentMode = .scaleAspectFit
        logoView.translatesAutoresizingMaskIntoConstraints = false

        let height: CGFloat = 20
        let aspect: CGFloat
        if let image = logoView.image, image.size.height > 0 {
            aspect = image.size.width / image.size.height
        } else {
            aspect = 1
        }
        let width = height * aspect

        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = true
        container.frame = CGRect(x: 0, y: 0, width: width, height: 44)
        container.addSubview(logoView)

        NSLayoutConstraint.activate([
            logoView.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            logoView.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            logoView.heightAnchor.constraint(equalToConstant: height),
            logoView.widthAnchor.constraint(equalToConstant: width)
        ])

        navigationItem.titleView = container
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        view.addSubview(searchBar)
        view.addSubview(collectionView)
        view.addSubview(loaderImageView)

        let searchLeading = searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor)
        let searchTrailing = searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        searchBarLeadingConstraint = searchLeading
        searchBarTrailingConstraint = searchTrailing
        
        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchLeading,
            searchTrailing,
            
            collectionView.topAnchor.constraint(equalTo: searchBar.bottomAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 0),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: 0),
            
            loaderImageView.centerXAnchor.constraint(equalTo: collectionView.centerXAnchor),
            loaderImageView.centerYAnchor.constraint(equalTo: collectionView.centerYAnchor),
            loaderImageView.widthAnchor.constraint(equalToConstant:60),
            loaderImageView.heightAnchor.constraint(equalToConstant: 60)
        ])
    }
    
    private func setLoaderHidden(_ hidden: Bool) {
        loaderImageView.isHidden = hidden
        if hidden {
            loaderImageView.layer.removeAnimation(forKey: "rotation")
        } else {
            let rotation = CABasicAnimation(keyPath: "transform.rotation.z")
            rotation.fromValue = 0
            rotation.toValue = CGFloat.pi * 2
            rotation.duration = 1
            rotation.repeatCount = .infinity
            loaderImageView.layer.add(rotation, forKey: "rotation")
        }
    }
}

extension NewsFeedViewController {
    private func makeLayout() -> UICollectionViewCompositionalLayout {
        UICollectionViewCompositionalLayout { _, environment in
            let isPad = environment.traitCollection.horizontalSizeClass == .regular

            if isPad {
                let itemSize = NSCollectionLayoutSize(
                    widthDimension: .fractionalWidth(0.5),
                    heightDimension: .estimated(320)
                )
                let item = NSCollectionLayoutItem(layoutSize: itemSize)

                let groupSize = NSCollectionLayoutSize(
                    widthDimension: .fractionalWidth(1.0),
                    heightDimension: .estimated(320)
                )
                let group = NSCollectionLayoutGroup.horizontal(
                    layoutSize: groupSize,
                    repeatingSubitem: item,
                    count: 2
                )
                group.interItemSpacing = .fixed(12)

                let section = NSCollectionLayoutSection(group: group)
                section.interGroupSpacing = 12
                section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 16, bottom: 16, trailing: 16)
                return section
            } else {
                let size = NSCollectionLayoutSize(
                    widthDimension: .fractionalWidth(1.0),
                    heightDimension: .estimated(300)
                )
                let item = NSCollectionLayoutItem(layoutSize: size)
                let group = NSCollectionLayoutGroup.vertical(layoutSize: size, subitems: [item])
                let section = NSCollectionLayoutSection(group: group)
                section.interGroupSpacing = 0
                return section
            }
        }
    }
    
    private func applySnapshot(_ news: [NewsModel]) {
        var snapshot = Snapshot()
        snapshot.appendSections([.main])
        snapshot.appendItems(news, toSection: .main)
        dataSource.apply(snapshot, animatingDifferences: true)
    }
}

extension NewsFeedViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        viewModel.searchText = searchText
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}

extension NewsFeedViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard
            let item = dataSource.itemIdentifier(for: indexPath),
            let urlString = item.fullUrl ?? item.url,
            let url = URL(string: urlString)
        else { return }
        let webVC = NewsWebViewController(url: url, title: item.title)
        navigationController?.pushViewController(webVC, animated: true)
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let height = scrollView.bounds.height
        guard contentHeight > 0 else { return }

        let distanceToBottom = contentHeight - offsetY - height
        if distanceToBottom < 200, viewModel.isCanLoadMore {
            viewModel.loadNews()
        }
    }
}

extension NewsFeedViewController: UICollectionViewDataSourcePrefetching {
    func collectionView(_ collectionView: UICollectionView, prefetchItemsAt indexPaths: [IndexPath]) {
        let width = UIScreen.main.bounds.width - 32
        let size = CGSize(width: width, height: width * 9.0 / 16.0)

        for indexPath in indexPaths {
            guard viewModel.news.indices.contains(indexPath.item),
                  let urlString = viewModel.news[indexPath.item].titleImageUrl,
                  let url = URL(string: urlString) else { continue }
            Task {
                _ = try? await ImageLoader.shared.image(from: url, targetSize: size)
            }
        }
    }
    
}


