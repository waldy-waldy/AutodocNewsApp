//
//  NewsFeedViewModel.swift
//  NewsApp
//
//  Created by neoviso on 20.08.26.
//

import Foundation
import Combine

final class NewsFeedViewModel {

    @Published private(set) var news: [NewsModel] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published var searchText = ""

    private var cancellables = Set<AnyCancellable>()
        
    private var allNews: [NewsModel] = []
    private let service: NewsServiceProtocol
    private var currentPage = 1
    private let pageSize = 15
    private var totalCount = 0
    
    var isCanLoadMore: Bool { allNews.count < totalCount }
    
    init(service: NewsServiceProtocol) {
        self.service = service
        $searchText
            .removeDuplicates()
            .debounce(for: .milliseconds(250), scheduler: RunLoop.main)
            .sink { [weak self] _ in
                self?.publish()
            }
            .store(in: &cancellables)
    }
    
    func loadNews() {
        guard !isLoading else { return }
        isLoading = true
        Task {
            do {
                let response = try await service.getNews(page: currentPage, pageAmount: pageSize)
                await MainActor.run {
                    if currentPage == 1 {
                        allNews = response.news
                    } else {
                        allNews.append(contentsOf: response.news)
                    }
                    totalCount = response.totalCount
                    currentPage += 1
                    errorMessage = nil
                    isLoading = false
                    publish()
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    errorMessage = "Не удалось загрузить новости"
                }
            }
        }
    }
    
    private func publish() {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        var result = allNews
        if !query.isEmpty {
            result = result.filter {
                $0.title.lowercased().contains(query) ||
                ($0.description?.lowercased().contains(query) ?? false)
            }
        }
        news = result
    }
}
