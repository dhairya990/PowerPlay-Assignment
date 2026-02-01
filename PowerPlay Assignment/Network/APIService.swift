//
//  APIService.swift
//  PowerPlay Assignment
//
//  Created by Dhairya bhardwaj on 01/02/26.
//

import Foundation

protocol ProductsServiceProtocol {
    func fetchProducts(
        page: Int,
        completion: @escaping (Result<ProductsResponse, Error>) -> Void
    )
}

final class APIService: ProductsServiceProtocol {

    static let shared = APIService()
    private init() {}

    func fetchProducts(
        page: Int,
        completion: @escaping (Result<ProductsResponse, Error>) -> Void
    ) {
        let urlString =
        "https://fakeapi.net/products?page=\(page)&limit=10&category=electronics"

        guard let url = URL(string: urlString) else { return }

        URLSession.shared.dataTask(with: url) { data, _, error in
            if let error {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
                return
            }

            guard let data else { return }

            do {
                let decoded = try JSONDecoder().decode(ProductsResponse.self, from: data)
                DispatchQueue.main.async {
                    completion(.success(decoded))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }.resume()
    }
}
