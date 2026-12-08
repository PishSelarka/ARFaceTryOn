//
//  GlassesCollectionViewCell.swift
//  ARKitWearGlassesOnFace
//
//  Created by Piyush Selarka on 01/03/24.
//

import UIKit

class GlassesCollectionViewCell: UICollectionViewCell {
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var glassesImageView: UIImageView!
    
    private let cornerRadius: CGFloat = 10
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        backView.layer.cornerRadius = cornerRadius
    }
    
    func setup(with imageName: String) {
        glassesImageView.image = UIImage(named: imageName)
    }
}
