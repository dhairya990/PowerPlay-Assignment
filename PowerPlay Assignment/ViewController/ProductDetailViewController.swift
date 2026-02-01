//
//  ProductDetailViewController.swift
//  PowerPlay Assignment
//
//  Created by Dhairya bhardwaj on 01/02/26.
//

import UIKit

class ProductDetailViewController: UIViewController {

    var product: Product!

    @IBOutlet weak var productImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var categoryLabel: UILabel!
    @IBOutlet weak var brandLabel: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    private func setupUI() {
        guard let product else { return }

        title = product.title
        titleLabel.text = product.title
        priceLabel.text = "₹\(product.price)"
        descriptionLabel.text = product.description
        categoryLabel.text = product.category
        brandLabel.text = product.brand

//        loadImage(from: product.image) // image url is not loading due to an wrong url
    }

    private func loadImage(from urlString: String) {
        guard let url = URL(string: urlString) else { return }

        productImageView.image = UIImage(systemName: "photo")
        productImageView.contentMode = .scaleAspectFill
        productImageView.clipsToBounds = true

        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let self, let data else { return }
            DispatchQueue.main.async {
                self.productImageView.image = UIImage(data: data)
            }
        }.resume()
    }
}
