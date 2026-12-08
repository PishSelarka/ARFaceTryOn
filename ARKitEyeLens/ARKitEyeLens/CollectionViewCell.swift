//
//  CollectionViewCell.swift
//  ARKitEyeLens
//
//  Created by MI-161 on 19/03/24.
//

import UIKit

class CollectionViewCell: UICollectionViewCell {
    @IBOutlet weak var lensImageView: UIImageView!
    
    func setup(with imageName: String) {
        lensImageView.image = UIImage(named: imageName)
    }
}
