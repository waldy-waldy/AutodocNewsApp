//
//  NewsService.swift
//  NewsApp
//
//  Created by neoviso on 20.08.26.
//

import Foundation

protocol NewsServiceProtocol {
    func getNews(page:Int, pageAmount: Int) async throws -> NewsResponse
}

enum NewsEndpoint {
    case news(page: Int, pageAmount: Int)

    var path: String {
        switch self {
        case .news(let page, let pageAmount):
            return "news/\(page)/\(pageAmount)"
        }
    }
}

final class NewsService: NewsServiceProtocol {
    private let baseURL = "https://webapi.autodoc.ru/api/"

    private func url(for endpoint: NewsEndpoint) throws -> URL {
        guard let url = URL(string: baseURL + endpoint.path) else {
            throw URLError(.badURL)
        }
        return url
    }
    
    func getNews(page: Int, pageAmount: Int) async throws -> NewsResponse {
        try await request(.news(page: page, pageAmount: pageAmount))
    }
    
    private func request<T: Decodable>(_ endpoint: NewsEndpoint) async throws -> T {
        let url = try url(for: endpoint)
        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }

        return try JSONDecoder().decode(T.self, from: data)
    }
}
