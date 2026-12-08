//
//  ViewController.swift
//  ARKitEyeLens
//
//  Created by Piyush Selarka on 13/03/24.
//

import UIKit
import ARKit

class ViewController: UIViewController {

    @IBOutlet weak var sceneView: ARSCNView!
    @IBOutlet weak var collectionView: UICollectionView!
    
    private var leftEyeNode: ImageNode?
    private var rightEyeNode: ImageNode?
    private var lensCount = 10
    /// Specify ARConfiguration
    private let faceTrackingConfiguration = ARFaceTrackingConfiguration()
    var lensImage: String = "lens0" {
        didSet {
            let image = UIImage(named: lensImage)
            rightEyeNode?.geometry?.firstMaterial?.diffuse.contents = image
            leftEyeNode?.geometry?.firstMaterial?.diffuse.contents = image
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Show a message instead of crashing on devices without a TrueDepth camera.
        guard ARFaceTrackingConfiguration.isSupported else {
            showUnsupportedMessage()
            return
        }
        /// Set sceneView delegate
        sceneView.delegate = self
        setupCollectionView()
        
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        guard ARFaceTrackingConfiguration.isSupported else { return }
        sceneView.session.run(faceTrackingConfiguration, options: [.resetTracking, .removeExistingAnchors])
    }
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        /// Pause session
        sceneView.session.pause()
    }
    private func setupCollectionView() {
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.collectionViewLayout = createCollectionViewLayout()
    }

    private func showUnsupportedMessage() {
        let label = UILabel()
        label.text = "Eye lens try-on needs an iPhone with Face ID (TrueDepth camera)."
        label.numberOfLines = 0
        label.textAlignment = .center
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            label.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
            label.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor),
        ])
    }
}
extension ViewController: ARSCNViewDelegate {
    func renderer(_ renderer: SCNSceneRenderer, nodeFor anchor: ARAnchor) -> SCNNode? {
       
        guard anchor is ARFaceAnchor, let device = sceneView.device else { return nil }

        /// Create node with face geometry
        let faceGeometry = ARSCNFaceGeometry(device: device)
        let node = SCNNode(geometry: faceGeometry)

        node.geometry?.firstMaterial?.colorBufferWriteMask = []

        /// Create eye ImageNodes
        let image = UIImage(named: lensImage)
        rightEyeNode = ImageNode(width: 0.015, height: 0.015, image: image)
        leftEyeNode = ImageNode(width: 0.015, height: 0.015, image: image)

        /// Change the origin of the eye nodes
        rightEyeNode?.pivot = SCNMatrix4MakeTranslation(0, 0, -0.01)
        leftEyeNode?.pivot = SCNMatrix4MakeTranslation(0, 0, -0.01)

        /// Add child nodes
        rightEyeNode.flatMap { node.addChildNode($0) }
        leftEyeNode.flatMap { node.addChildNode($0) }

        return node
    }
    
    func renderer(_ renderer: SCNSceneRenderer, didUpdate node: SCNNode, for anchor: ARAnchor) {
        
        guard let faceAnchor = anchor as? ARFaceAnchor,
            let faceGeometry = node.geometry as? ARSCNFaceGeometry else { return }

        /// Update the geometry displayed on screen to be now conformed by the anchor calculated
        faceGeometry.update(from: faceAnchor.geometry)

        /// Update node transforms
        leftEyeNode?.simdTransform = faceAnchor.leftEyeTransform
        rightEyeNode?.simdTransform = faceAnchor.rightEyeTransform
    }
}

extension ViewController: UICollectionViewDelegate,UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        lensCount
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionViewCell", for: indexPath) as! CollectionViewCell
        let imageName = "lens\(indexPath.row)"
        cell.setup(with: imageName)
        
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        lensImage = "lens\(indexPath.row)"
    }
    
    private func createCollectionViewLayout() -> UICollectionViewCompositionalLayout {
        return UICollectionViewCompositionalLayout { (section, _) -> NSCollectionLayoutSection? in
            if section == 0 {
                // item
                let item = NSCollectionLayoutItem(
                    layoutSize: NSCollectionLayoutSize(
                        widthDimension: .fractionalWidth(1/5),
                        heightDimension: .fractionalHeight(1)
                    )
                )
                item.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 8)
                
                // group
                let group = NSCollectionLayoutGroup.horizontal(
                    layoutSize: NSCollectionLayoutSize(
                        widthDimension: .fractionalWidth(1),
                        heightDimension: .absolute(70)
                    ),
                    repeatingSubitem: item,
                    count: 5
                )
                group.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)
                
                // section
                let section = NSCollectionLayoutSection(group: group)
                section.orthogonalScrollingBehavior = .continuous
                section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 10, bottom: 0, trailing: 10)
                
                // return
                return section
                
            }
            return nil
        }
    }
}
