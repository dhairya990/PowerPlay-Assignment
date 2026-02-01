//
//  ProductsViewController.swift
//  PowerPlay Assignment
//
//  Created by Dhairya Bhardwaj on 01/02/26.
//

import UIKit

class ProductsViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!

    private let viewModel = ProductsViewModel()
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    private let errorView = UIView()
    private let noDataLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.register(
            UINib(nibName: "ProductsTableViewCell", bundle: nil),
            forCellReuseIdentifier: "ProductsTableViewCell"
        )

        title = "Products"
        setupTableView()
        setupLoader()
        setupNoDataView()
        setupErrorView()

        viewModel.delegate = self
        viewModel.fetchProducts()
    }

    private func setupTableView() {
        tableView.dataSource = self
        tableView.delegate = self
        tableView.tableFooterView = UIView()
    }

    private func setupLoader() {
        activityIndicator.center = view.center
        activityIndicator.hidesWhenStopped = true
        view.addSubview(activityIndicator)
    }

    private func setupNoDataView() {
        noDataLabel.text = "No Products Found"
        noDataLabel.textAlignment = .center
        noDataLabel.textColor = .gray
        noDataLabel.isHidden = true
        noDataLabel.frame = view.bounds
        view.addSubview(noDataLabel)
    }

    private func setupErrorView() {
        errorView.frame = view.bounds
        errorView.backgroundColor = .systemBackground
        errorView.isHidden = true

        let label = UILabel()
        label.text = "Something went wrong"
        label.textAlignment = .center
        label.frame = CGRect(
            x: 0,
            y: view.center.y - 30,
            width: view.frame.width,
            height: 30
        )

        let retryButton = UIButton(type: .system)
        retryButton.setTitle("Retry", for: .normal)
        retryButton.frame = CGRect(
            x: (view.frame.width - 120) / 2,
            y: view.center.y + 10,
            width: 120,
            height: 44
        )
        retryButton.addTarget(self, action: #selector(retryTapped), for: .touchUpInside)

        errorView.addSubview(label)
        errorView.addSubview(retryButton)
        view.addSubview(errorView)
    }

    @objc private func retryTapped() {
        errorView.isHidden = true
        viewModel.fetchProducts()
    }
}

extension ProductsViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView,
                   numberOfRowsInSection section: Int) -> Int {
        viewModel.products.count
    }

    func tableView(_ tableView: UITableView,
                   cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: "ProductsTableViewCell",
            for: indexPath
        ) as! ProductsTableViewCell

        cell.configure(with: viewModel.products[indexPath.row])
        return cell
    }
}

// MARK: - UITableView Delegate
extension ProductsViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView,
                   didSelectRowAt indexPath: IndexPath) {

        tableView.deselectRow(at: indexPath, animated: true)

        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let vc = storyboard.instantiateViewController(
            withIdentifier: "ProductDetailViewController"
        ) as! ProductDetailViewController

        vc.product = viewModel.products[indexPath.row]
        navigationController?.pushViewController(vc, animated: true)
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let height = scrollView.frame.height

        if offsetY > contentHeight - height - 100 {
            viewModel.loadNextPageIfNeeded()
        }
    }
}

// MARK: - ViewModel Delegate
extension ProductsViewController: ProductsViewModelDelegate {

    func showLoading(_ show: Bool) {
        show ? activityIndicator.startAnimating()
             : activityIndicator.stopAnimating()
    }

    func didUpdateProducts() {
        tableView.reloadData()
        noDataLabel.isHidden = !viewModel.products.isEmpty
    }

    func didFailWithError(_ error: Error) {
        print("Error:", error.localizedDescription)
        errorView.isHidden = false
    }
}
