//
//  ViewController.swift
//  ARKitMustache
//
//  Created by Piyush Selarka on 30/07/24.
//

import UIKit
import ARKit

class ViewController: UIViewController {

    @IBOutlet weak var scnView: ARSCNView!
    
    private var currentFaceNode: SCNNode?
    /// Loaded once; each style clones its nodes from here.
    private lazy var mustacheScene = SCNScene(named: "mustache.scn")
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setupARSession()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        scnView.session.pause()
    }
    
    private func setupUI() {
        scnView.delegate = self
    }
    private func setupARSession() {
        // Exit if the device doesn't support AR face tracking
        guard ARFaceTrackingConfiguration.isSupported else {
            print("AR Face Tracking is not supported on this device.")
            return
        }
        
        let configuration = ARFaceTrackingConfiguration()
        // Reset face tracking and any existing anchors when session starts
        scnView.session.run(configuration, options: [.resetTracking, .removeExistingAnchors])
    }
    
    //MARK: - Select mustache methods
    @IBAction func changeSegment(_ sender: UISegmentedControl) {
        let selectedIndex = sender.selectedSegmentIndex
        let mustacheStyle = sender.titleForSegment(at: selectedIndex) ?? "Twirly"
        updateMustache(style: mustacheStyle)
    }
    private func updateMustache(style: String) {
        guard let faceNode = currentFaceNode else { return }
        
        // Remove existing mustache nodes (collect first, so we don't mutate while enumerating)
        faceNode.childNodes(passingTest: { node, _ in node.name == "Mustache" })
            .forEach { $0.removeFromParentNode() }
        addMustache(to: faceNode, style: style)
    }
    
}

extension ViewController: ARSCNViewDelegate {
    func renderer(_ renderer: SCNSceneRenderer, didAdd node: SCNNode, for anchor: ARAnchor) {
        guard anchor is ARFaceAnchor else { return }
        
        // Perform on main thread since it updates the UI
        DispatchQueue.main.async {
            self.currentFaceNode = node
            self.addMustache(to: node, style: "Twirly")
        }
    }
    
    private func addMustache(to node: SCNNode, style: String) {
        let mustacheNames: [String]
        
        // Use switch statement on mustache style for simplicity and in case more mustaches are added
        switch style {
        case "Twirly":
            mustacheNames = ["Moustache_A_Left", "Moustache_A_Right"]
        case "Classic":
            mustacheNames = ["Moustache_C_Left", "Moustache_C_Right"]
        case "Thin":
            mustacheNames = ["Moustache_D_Left", "Moustache_D_Right"]
        default:
            mustacheNames = []
            print("No valid mustache style selected. Provided style: \(style)")
        }
        
        for name in mustacheNames {
            if let mustacheNode = createMustacheNode(named: name) {
                // Each node is only 1/2 of mustache
                mustacheNode.position = SCNVector3(x: (name.contains("Left") ? -1 : 1) * 0.0215, y: -0.03, z: 0.06)
                mustacheNode.scale = SCNVector3(x: 0.02, y: 0.15, z: 0.2)
                mustacheNode.name = "Mustache"
                node.addChildNode(mustacheNode)
            }
        }
    }
    
    // Responsible for loading mustache from .scn file
    private func createMustacheNode(named nodeName: String) -> SCNNode? {
        guard let mustacheNode = mustacheScene?.rootNode.childNode(withName: nodeName, recursively: true) else {
            NSLog("Failed to load the node: \(nodeName) from mustache.scn")
            return nil
        }
        return mustacheNode.clone()
    }
}
