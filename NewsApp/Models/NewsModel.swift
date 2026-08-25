//
//  NewsModel.swift
//  NewsApp
//
//  Created by neoviso on 20.08.26.
//

import Foundation

struct NewsResponse: Decodable {
    let news: [NewsModel]
    let totalCount: Int
}

struct NewsModel: Decodable, Hashable {
    let id: Int
    let title: String
    let description: String?
    let publishedDate: String?
    let url: String?
    let fullUrl: String?
    let titleImageUrl: String?
    let categoryType: String?
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: NewsModel, rhs: NewsModel) -> Bool {
        return lhs.id == rhs.id
    }
}
