//
//  ProductsViewModel.swift
//  PowerPlay Assignment
//
//  Created by Dhairya bhardwaj on 01/02/26.
//

import Foundation

protocol ProductsViewModelDelegate: AnyObject {
    func didUpdateProducts()
    func didFailWithError(_ error: Error)
    func showLoading(_ show: Bool)
}


final class ProductsViewModel {

    weak var delegate: ProductsViewModelDelegate?

    private let service: ProductsServiceProtocol
    private(set) var products: [Product] = []

    private var currentPage = 0
    private var nextPage: Int?
    private var isLoading = false

    init(service: ProductsServiceProtocol = APIService.shared as! ProductsServiceProtocol) {
        self.service = service
    }

    func fetchProducts() {
        guard !isLoading else { return }
        isLoading = true
        delegate?.showLoading(true)

        service.fetchProducts(page: currentPage) { [weak self] result in
            guard let self else { return }
            self.isLoading = false
            self.delegate?.showLoading(false)

            switch result {
            case .success(let response):
                self.products.append(contentsOf: response.data)
                self.calculateNextPage(from: response.pagination)
                self.delegate?.didUpdateProducts()

            case .failure(let error):
                self.delegate?.didFailWithError(error)
            }
        }
    }

    private func calculateNextPage(from pagination: Pagination) {
        let totalPages = Int(
            ceil(Double(pagination.total) / Double(pagination.limit))
        )

        if pagination.page < totalPages - 1 {
            nextPage = pagination.page + 1
            currentPage = pagination.page
        } else {
            nextPage = nil
        }
    }

    func loadNextPageIfNeeded() {
        guard let nextPage else { return }
        currentPage = nextPage
        fetchProducts()
    }
}
