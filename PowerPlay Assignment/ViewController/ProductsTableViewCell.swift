//
//  ProductsTableViewCell.swift
//  PowerPlay Assignment
//
//  Created by Dhairya bhardwaj on 01/02/26.
//

import UIKit

class ProductsTableViewCell: UITableViewCell {

    @IBOutlet weak var productImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var categoryLabel: UILabel!
    @IBOutlet weak var priceLabel: UILabel!

    private var currentImageURL: URL?

    override func awakeFromNib() {
        super.awakeFromNib()
        productImageView.contentMode = .scaleAspectFill
        productImageView.clipsToBounds = true
        productImageView.image = UIImage(systemName: "photo")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        productImageView.image = UIImage(systemName: "photo")
        currentImageURL = nil
    }

    func configure(with product: Product) {
        titleLabel.text = product.title
        descriptionLabel.text = product.description
        categoryLabel.text = product.category
        priceLabel.text = "₹\(product.price)"
        productImageView.image = UIImage(systemName: "photo")

        ImageLoader.shared.loadImage(from: product.image) { [weak self] image in
            self?.productImageView.image = image
        }
    }



    private func loadImage(from urlString: String) {
        guard let url = URL(string: urlString) else { return }
        currentImageURL = url

        URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            guard let self else { return }
            guard let data, error == nil else { return }
            if self.currentImageURL == url {
                DispatchQueue.main.async {
                    self.productImageView.image = UIImage(data: data)
                }
            }
        }.resume()
    }
}
