import SwiftUI
import SceneKit

struct NovaCreatureView: UIViewRepresentable {
    var compact = false

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.scene = makeScene()
        view.backgroundColor = .clear
        view.isPlaying = true
        view.antialiasingMode = .multisampling4X
        view.rendersContinuously = true
        view.preferredFramesPerSecond = 30
        view.pointOfView = view.scene?.rootNode.childNode(withName: "camera", recursively: true)
        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {}

    private func makeScene() -> SCNScene {
        let scene = SCNScene()
        scene.background.contents = UIColor.clear

        let camera = SCNCamera()
        camera.fieldOfView = compact ? 38 : 34
        let cameraNode = SCNNode()
        cameraNode.name = "camera"
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 0, compact ? 5.2 : 5.8)
        scene.rootNode.addChildNode(cameraNode)

        let ambient = SCNNode()
        ambient.light = SCNLight()
        ambient.light?.type = .ambient
        ambient.light?.color = UIColor(white: 0.48, alpha: 1)
        ambient.light?.intensity = 360
        scene.rootNode.addChildNode(ambient)

        let key = SCNNode()
        key.light = SCNLight()
        key.light?.type = .omni
        key.light?.color = UIColor(red: 0.72, green: 0.58, blue: 1, alpha: 1)
        key.light?.intensity = 850
        key.position = SCNVector3(-3, 3, 4)
        scene.rootNode.addChildNode(key)

        let rim = SCNNode()
        rim.light = SCNLight()
        rim.light?.type = .omni
        rim.light?.color = UIColor(red: 0.35, green: 0.12, blue: 0.95, alpha: 1)
        rim.light?.intensity = 1100
        rim.position = SCNVector3(3, 0, -2)
        scene.rootNode.addChildNode(rim)

        let creature = SCNNode()
        creature.name = "creature"
        scene.rootNode.addChildNode(creature)

        let body = SCNSphere(radius: compact ? 0.68 : 0.84)
        body.segmentCount = 64
        let skin = SCNMaterial()
        skin.diffuse.contents = UIColor(red: 0.018, green: 0.014, blue: 0.035, alpha: 1)
        skin.metalness.contents = 0.82
        skin.roughness.contents = 0.16
        skin.specular.contents = UIColor(white: 0.95, alpha: 1)
        skin.lightingModel = .physicallyBased
        body.materials = [skin]
        let bodyNode = SCNNode(geometry: body)
        bodyNode.scale = SCNVector3(1.0, 1.10, 0.78)
        bodyNode.position = SCNVector3(0, 0.20, 0)
        creature.addChildNode(bodyNode)

        // A soft lower body makes the silhouette read as a tiny floating creature,
        // rather than a plain sphere. It sits behind the face and under the hood.
        let lowerBody = SCNSphere(radius: compact ? 0.38 : 0.46)
        let lowerMaterial = skin.copy() as! SCNMaterial
        lowerMaterial.diffuse.contents = UIColor(red: 0.025, green: 0.018, blue: 0.045, alpha: 1)
        lowerBody.materials = [lowerMaterial]
        let lowerNode = SCNNode(geometry: lowerBody)
        lowerNode.scale = SCNVector3(0.82, 0.92, 0.72)
        lowerNode.position = SCNVector3(0, -0.64, -0.04)
        creature.addChildNode(lowerNode)

        // The oversized rear hood gives NOVA the rounded, mysterious silhouette
        // from the approved character concept while keeping the face unobstructed.
        let hood = SCNSphere(radius: compact ? 0.88 : 1.06)
        let hoodMaterial = skin.copy() as! SCNMaterial
        hoodMaterial.diffuse.contents = UIColor(red: 0.012, green: 0.009, blue: 0.025, alpha: 1)
        hoodMaterial.metalness.contents = 0.9
        hoodMaterial.roughness.contents = 0.13
        hood.materials = [hoodMaterial]
        let hoodNode = SCNNode(geometry: hood)
        hoodNode.scale = SCNVector3(1.12, 1.12, 0.68)
        hoodNode.position = SCNVector3(0, 0.22, -0.24)
        creature.addChildNode(hoodNode)
        creature.insertChildNode(hoodNode, at: 0)

        // Small curved side fins give the silhouette a living, non-robotic character.
        for side: Float in [-1, 1] {
            let fin = SCNSphere(radius: 0.27)
            let finMaterial = SCNMaterial()
            finMaterial.diffuse.contents = UIColor(red: 0.035, green: 0.022, blue: 0.065, alpha: 1)
            finMaterial.metalness.contents = 0.72
            finMaterial.roughness.contents = 0.22
            fin.materials = [finMaterial]
            let finNode = SCNNode(geometry: fin)
            finNode.scale = SCNVector3(0.62, 1.02, 0.48)
            finNode.position = SCNVector3(side * 0.88, 0.46, -0.16)
            finNode.eulerAngles.z = side * -0.42
            creature.addChildNode(finNode)
            let sway = SCNAction.sequence([
                .rotateTo(x: 0, y: 0, z: CGFloat(side) * -0.30, duration: 1.8, usesShortestUnitArc: true),
                .rotateTo(x: 0, y: 0, z: CGFloat(side) * -0.48, duration: 1.8, usesShortestUnitArc: true)
            ])
            finNode.runAction(.repeatForever(sway))
        }

        let eyeGlow = UIColor(red: 0.72, green: 0.52, blue: 1, alpha: 1)
        for side: Float in [-1, 1] {
            let eyeSocket = SCNSphere(radius: 0.19)
            let socketMat = SCNMaterial()
            socketMat.diffuse.contents = UIColor(red: 0.07, green: 0.035, blue: 0.12, alpha: 1)
            socketMat.emission.contents = UIColor(red: 0.19, green: 0.08, blue: 0.35, alpha: 1)
            socketMat.roughness.contents = 0.3
            eyeSocket.materials = [socketMat]
            let socketNode = SCNNode(geometry: eyeSocket)
            socketNode.scale = SCNVector3(1.0, 1.16, 0.38)
            socketNode.position = SCNVector3(side * 0.29, 0.34, 0.68)
            creature.addChildNode(socketNode)

            let eye = SCNSphere(radius: 0.105)
            let eyeMat = SCNMaterial()
            eyeMat.diffuse.contents = eyeGlow
            eyeMat.emission.contents = eyeGlow
            eyeMat.emission.intensity = 1.25
            eyeMat.roughness.contents = 0.12
            eye.materials = [eyeMat]
            let eyeNode = SCNNode(geometry: eye)
            eyeNode.name = side < 0 ? "leftEye" : "rightEye"
            eyeNode.scale = SCNVector3(0.72, 1.45, 0.45)
            eyeNode.position = SCNVector3(side * 0.29, 0.34, 0.77)
            creature.addChildNode(eyeNode)

            let blinkDown = SCNAction.customAction(duration: 0.09) { node, elapsed in
                let progress = min(Float(elapsed) / 0.09, 1)
                node.scale.y = 1.45 - (1.37 * progress)
            }
            let blinkUp = SCNAction.customAction(duration: 0.13) { node, elapsed in
                let progress = min(Float(elapsed) / 0.13, 1)
                node.scale.y = 0.08 + (1.37 * progress)
            }
            let blink = SCNAction.sequence([
                .wait(duration: Double.random(in: 2.4...4.2)),
                blinkDown,
                blinkUp
            ])
            eyeNode.runAction(.repeatForever(blink))
        }

        let mouth = SCNCapsule(capRadius: 0.035, height: 0.12)
        let mouthMat = SCNMaterial()
        mouthMat.diffuse.contents = UIColor(red: 0.48, green: 0.31, blue: 0.72, alpha: 1)
        mouthMat.emission.contents = UIColor(red: 0.28, green: 0.12, blue: 0.48, alpha: 1)
        mouth.materials = [mouthMat]
        let mouthNode = SCNNode(geometry: mouth)
        mouthNode.eulerAngles.z = .pi / 2
        mouthNode.scale = SCNVector3(1, 0.55, 0.6)
        mouthNode.position = SCNVector3(0, 0.00, 0.75)
        creature.addChildNode(mouthNode)

        let halo = SCNTorus(ringRadius: compact ? 1.0 : 1.28, pipeRadius: 0.008)
        let haloMat = SCNMaterial()
        haloMat.diffuse.contents = UIColor(red: 0.56, green: 0.35, blue: 0.95, alpha: 1)
        haloMat.emission.contents = UIColor(red: 0.25, green: 0.10, blue: 0.55, alpha: 1)
        halo.materials = [haloMat]
        let haloNode = SCNNode(geometry: halo)
        haloNode.eulerAngles.x = .pi * 0.38
        haloNode.position.z = -0.38
        creature.addChildNode(haloNode)
        haloNode.runAction(.repeatForever(.rotateBy(x: 0.12, y: 0.22, z: 0.7, duration: 18)))

        let float = SCNAction.sequence([
            .moveBy(x: 0, y: 0.09, z: 0, duration: 2.3),
            .moveBy(x: 0, y: -0.18, z: 0, duration: 4.6),
            .moveBy(x: 0, y: 0.09, z: 0, duration: 2.3)
        ])
        creature.runAction(.repeatForever(float))
        creature.runAction(.repeatForever(.sequence([
            .rotateTo(x: 0.035, y: -0.07, z: -0.025, duration: 2.8),
            .rotateTo(x: -0.025, y: 0.07, z: 0.025, duration: 3.2)
        ])))

        return scene
    }
}
