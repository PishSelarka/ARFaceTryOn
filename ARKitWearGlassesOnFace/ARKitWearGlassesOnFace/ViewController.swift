//
//  ViewController.swift
//  ARKitWearGlassesOnFace
//
//  Created by Piyush Selarka on 01/03/24.
//

import UIKit
import ARKit

private let glassplaneWidth: CGFloat = 0.13
private let glassplaneHeight: CGFloat = 0.06
private let glassnodeYPosition: Float = 0.022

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
    /// Last blink and brow state, so a gesture fires once when it starts, not on every frame it's held.
    private var lastBlinkStatus: BlinkStatus = .none
    private var wasBrowRaised = false
    
    private var scaling: CGFloat = 1
    
    private var isCollectionOpened = false {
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
        guard ARFaceTrackingConfiguration.isSupported else { return }

        let configuration = ARFaceTrackingConfiguration()
        configuration.isLightEstimationEnabled = true
        // One glasses node can only be on one face at a time.
        configuration.maximumNumberOfTrackedFaces = 1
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
        collectionBottomConstraint.constant = isCollectionOpened ? 0 : -glassesView.bounds.size.height
        UIView.animate(withDuration: 0.25) {
            self.calibrationButton.alpha = self.isCollectionOpened ? 0 : 1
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
        guard anchor is ARFaceAnchor, let device = sceneView.device else {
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
        
        // Raise your eyebrows to get a random pair of glasses (once per raise, not every frame).
        let browRaised = (faceAnchor.blendShapes[.browInnerUp]?.floatValue ?? 0) > 0.7
        if browRaised && !wasBrowRaised {
            updateGlasses(with: Int.random(in: 0..<glassesCount))
        }
        wasBrowRaised = browRaised

        var blinkStatus: BlinkStatus = .none
        // The values are mirrored: .eyeBlinkLeft is the user's right eye.
        if (faceAnchor.blendShapes[.eyeBlinkLeft]?.floatValue ?? 0) > 0.6 {
            blinkStatus = .rightEye
        }
        if (faceAnchor.blendShapes[.eyeBlinkRight]?.floatValue ?? 0) > 0.6 {
            blinkStatus = blinkStatus == .rightEye ? .bothEyes : .leftEye
        }

        // Only react when a wink starts; holding an eye closed used to toggle the panel every frame.
        let previousBlinkStatus = lastBlinkStatus
        lastBlinkStatus = blinkStatus
        guard blinkStatus != previousBlinkStatus else {
            faceGeometry.update(from: faceAnchor.geometry)
            return
        }

        if blinkStatus == .leftEye {
            DispatchQueue.main.async {
                self.isCalibrationOpened = false
                self.isCollectionOpened = !self.isCollectionOpened
                
            }
        } else if blinkStatus == .rightEye {
            DispatchQueue.main.async {
                self.isCollectionOpened = false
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
        isCollectionOpened = !isCollectionOpened
    }
    
    @IBAction func calibrationDidTap(_ sender: UIButton) {
        isCalibrationOpened = !isCalibrationOpened
    }
    
    @IBAction func sceneViewDidTap(_ sender: UITapGestureRecognizer) {
        isCollectionOpened = false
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
