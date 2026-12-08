//
//  ViewController.swift
//  ARKitWearGlassesOnFace
//
//  Created by MI-161 on 01/03/24.
//

import UIKit
import ARKit

private let glassplaneWidth: CGFloat = 0.13
private let glassplaneHeight: CGFloat = 0.06
private let glassnodeYPosition: Float = 0.022

//private let lipsplaneWidth: CGFloat = 0.063
//private let lipsplaneHeight: CGFloat = 0.028
//private let lipsnodeYPosition: Float = -0.037

private let minPositionDistance: Float = 0.0025
private let minScaling: CGFloat = 0.025
private let cellIdentifier = "GlassesCollectionViewCell"
private let glassesCount = 9

private enum BlinkStatus {
    case leftEye
    case rightEye
    case bothEyes
    case none
}

class ViewController: UIViewController {
    
    @IBOutlet weak var sceneView: ARSCNView!
    @IBOutlet weak var glassesView: UIView!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var calibrationView: UIView!
    @IBOutlet weak var calibrationTransparentView: UIView!
    @IBOutlet weak var collectionBottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var calibrationBottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var collectionButton: UIButton!
    @IBOutlet weak var calibrationButton: UIButton!
    @IBOutlet weak var alertLabel: UILabel!
    
    private let glassesPlane = SCNPlane(width: glassplaneWidth, height: glassplaneHeight)
    private let glassesNode = SCNNode()
    private let lipsNode = SCNNode()
    
    private var scaling: CGFloat = 1
    
    private var isCollecionOpened = false {
        didSet {
            updateCollectionPosition()
        }
    }
    private var isCalibrationOpened = false {
        didSet {
            updateCalibrationPosition()
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        guard ARFaceTrackingConfiguration.isSupported else {
            alertLabel.text = "Face tracking is not supported on this device"
            return
        }
        
        sceneView.delegate = self
        
        setupCollectionView()
        setupCalibrationView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        let configuration = ARFaceTrackingConfiguration()
        configuration.isLightEstimationEnabled = true
        configuration.maximumNumberOfTrackedFaces = 10
        sceneView.session.run(configuration, options: [.resetTracking, .removeExistingAnchors])
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        sceneView.session.pause()
    }
    
    private func setupCollectionView() {
        collectionBottomConstraint.constant = -glassesView.bounds.size.height
    }
    
    private func setupCalibrationView() {
        calibrationTransparentView.layer.cornerRadius = 10.0
        calibrationBottomConstraint.constant = -calibrationView.bounds.size.height
    }
    
    private func updateGlasses(with index: Int) {
        let imageName = "glasses\(index)"
        glassesPlane.firstMaterial?.diffuse.contents = UIImage(named: imageName)
    }
    
    private func updateCollectionPosition() {
        collectionBottomConstraint.constant = isCollecionOpened ? 0 : -glassesView.bounds.size.height
        UIView.animate(withDuration: 0.25) {
            self.calibrationButton.alpha = self.isCollecionOpened ? 0 : 1
            self.view.layoutIfNeeded()
        }
    }
    
    private func updateCalibrationPosition() {
        calibrationBottomConstraint.constant = isCalibrationOpened ? 0 : -calibrationView.bounds.size.height
        UIView.animate(withDuration: 0.25) {
            self.collectionButton.alpha = self.isCalibrationOpened ? 0 : 1
            self.view.layoutIfNeeded()
        }
    }
    
    private func updateSize() {
        glassesPlane.width = scaling * glassplaneWidth
        glassesPlane.height = scaling * glassplaneHeight
    }
    
}

// MARK: - ARSCNViewDelegate
extension ViewController: ARSCNViewDelegate {
    func renderer(_ renderer: SCNSceneRenderer, nodeFor anchor: ARAnchor) -> SCNNode? {
        guard let device = sceneView.device else {
            return nil
        }
        
        let faceGeometry = ARSCNFaceGeometry(device: device)
        let faceNode = SCNNode(geometry: faceGeometry)
        faceNode.geometry?.firstMaterial?.transparency = 0
        
        glassesPlane.firstMaterial?.isDoubleSided = true
        updateGlasses(with: 0)
        glassesNode.position.z = faceNode.boundingBox.max.z * 3 / 4
        glassesNode.position.y = glassnodeYPosition
        glassesNode.geometry = glassesPlane
        faceNode.addChildNode(glassesNode)
        
        return faceNode
    }
    
    func renderer(_ renderer: SCNSceneRenderer, didUpdate node: SCNNode, for anchor: ARAnchor) {
        guard let faceAnchor = anchor as? ARFaceAnchor, let faceGeometry = node.geometry as? ARSCNFaceGeometry else {
            return
        }
        
        if let browInnerUp = faceAnchor.blendShapes[.browInnerUp] as? Float, browInnerUp > 0.7 {
            print(browInnerUp)
            updateGlasses(with: Int.random(in: 0..<glassesCount))
        }
 
        var blinkStatus:BlinkStatus = .none
        // check blink status
        // the values are mirrored, .eyeBlinkLeft is referred to the right eye
        if let leftEyeBlink = faceAnchor.blendShapes[.eyeBlinkLeft] as? Float {
            if leftEyeBlink > 0.6 {
                blinkStatus = .rightEye
            }
        }
        if let rightEyeBlink = faceAnchor.blendShapes[.eyeBlinkRight] as? Float {
            if rightEyeBlink > 0.6 {
                blinkStatus = blinkStatus == .rightEye ? .bothEyes : .leftEye
            }
        }
    
        if blinkStatus == .leftEye {
            DispatchQueue.main.async {
                self.isCalibrationOpened = false
                self.isCollecionOpened = !self.isCollecionOpened
                
            }
        } else if blinkStatus == .rightEye {
            DispatchQueue.main.async {
                self.isCollecionOpened = false
                self.isCalibrationOpened = !self.isCalibrationOpened
            }
        }
        
        faceGeometry.update(from: faceAnchor.geometry)
    }
}

// MARK: - Collection View
extension ViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return glassesCount
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: cellIdentifier, for: indexPath) as! GlassesCollectionViewCell
        let imageName = "glasses\(indexPath.row)"
        cell.setup(with: imageName)
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        updateGlasses(with: indexPath.row)
    }
}

// MARK: - Actions
extension ViewController {
    
    @IBAction func collectionDidTap(_ sender: UIButton) {
        isCollecionOpened = !isCollecionOpened
    }
    
    @IBAction func calibrationDidTap(_ sender: UIButton) {
        isCalibrationOpened = !isCalibrationOpened
    }
    
    @IBAction func sceneViewDidTap(_ sender: UITapGestureRecognizer) {
        isCollecionOpened = false
        isCalibrationOpened = false
    }
    
    @IBAction func upDidTap(_ sender: UIButton) {
        glassesNode.position.y += minPositionDistance
    }
    
    @IBAction func downDidTap(_ sender: UIButton) {
        glassesNode.position.y -= minPositionDistance
    }
    
    @IBAction func leftDidTap(_ sender: UIButton) {
        glassesNode.position.x -= minPositionDistance
    }
    
    @IBAction func rightDidTap(_ sender: UIButton) {
        glassesNode.position.x += minPositionDistance
    }
    
    @IBAction func farDidTap(_ sender: UIButton) {
        glassesNode.position.z += minPositionDistance
    }
    
    @IBAction func closerDidTap(_ sender: UIButton) {
        glassesNode.position.z -= minPositionDistance
    }
    
    @IBAction func biggerDidTap(_ sender: UIButton) {
        scaling += minScaling
        updateSize()
    }
    
    @IBAction func smallerDidTap(_ sender: UIButton) {
        scaling -= minScaling
        updateSize()
    }
}
