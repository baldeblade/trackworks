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
        camera.fieldOfView = compact ? 39 : 37
        let cameraNode = SCNNode()
        cameraNode.name = "camera"
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 0, compact ? 5.0 : 5.25)
        scene.rootNode.addChildNode(cameraNode)

        let ambient = SCNNode()
        ambient.light = SCNLight()
        ambient.light?.type = .ambient
        ambient.light?.color = UIColor(white: 0.62, alpha: 1)
        ambient.light?.intensity = 420
        scene.rootNode.addChildNode(ambient)

        let key = SCNNode()
        key.light = SCNLight()
        key.light?.type = .omni
        key.light?.color = UIColor(red: 0.72, green: 0.57, blue: 1, alpha: 1)
        key.light?.intensity = 950
        key.position = SCNVector3(-2.6, 2.8, 3.8)
        scene.rootNode.addChildNode(key)

        let rim = SCNNode()
        rim.light = SCNLight()
        rim.light?.type = .omni
        rim.light?.color = UIColor(red: 0.38, green: 0.12, blue: 1, alpha: 1)
        rim.light?.intensity = 1250
        rim.position = SCNVector3(2.8, 0.3, -1.7)
        scene.rootNode.addChildNode(rim)

        let creature = SCNNode()
        creature.name = "creature"
        scene.rootNode.addChildNode(creature)

        let shell = SCNMaterial()
        shell.diffuse.contents = UIColor(red: 0.018, green: 0.012, blue: 0.035, alpha: 1)
        shell.metalness.contents = 0.88
        shell.roughness.contents = 0.19
        shell.specular.contents = UIColor(white: 1, alpha: 1)
        shell.lightingModel = .physicallyBased

        // Deep hood sits behind the face and creates the recognisable silhouette.
        let hood = SCNSphere(radius: compact ? 0.78 : 0.94)
        hood.segmentCount = 72
        hood.materials = [shell]
        let hoodNode = SCNNode(geometry: hood)
        hoodNode.scale = SCNVector3(1.13, 1.10, 0.82)
        hoodNode.position = SCNVector3(0, 0.18, -0.22)
        creature.addChildNode(hoodNode)

        // Face is a softer, slightly forward oval, not a featureless oversized ball.
        let face = SCNSphere(radius: compact ? 0.63 : 0.76)
        face.segmentCount = 72
        let faceMat = shell.copy() as! SCNMaterial
        faceMat.diffuse.contents = UIColor(red: 0.027, green: 0.019, blue: 0.050, alpha: 1)
        faceMat.roughness.contents = 0.24
        face.materials = [faceMat]
        let faceNode = SCNNode(geometry: face)
        faceNode.scale = SCNVector3(1.02, 1.02, 0.66)
        faceNode.position = SCNVector3(0, 0.18, 0.20)
        creature.addChildNode(faceNode)

        // Hood crown and cheek contours add a designed, character-like outline.
        for side: Float in [-1, 1] {
            let cheek = SCNSphere(radius: 0.25)
            cheek.materials = [shell]
            let cheekNode = SCNNode(geometry: cheek)
            cheekNode.scale = SCNVector3(0.70, 1.18, 0.62)
            cheekNode.position = SCNVector3(side * 0.70, 0.12, 0.02)
            creature.addChildNode(cheekNode)

            let fin = SCNSphere(radius: compact ? 0.25 : 0.31)
            fin.materials = [shell]
            let finNode = SCNNode(geometry: fin)
            finNode.scale = SCNVector3(0.56, 1.30, 0.52)
            finNode.position = SCNVector3(side * 0.91, 0.48, -0.18)
            finNode.eulerAngles.z = side * -0.55
            creature.addChildNode(finNode)
            let sway = SCNAction.sequence([
                .rotateTo(x: 0, y: 0, z: CGFloat(side) * -0.42, duration: 1.7),
                .rotateTo(x: 0, y: 0, z: CGFloat(side) * -0.62, duration: 1.7)
            ])
            finNode.runAction(.repeatForever(sway))
        }

        // Tiny floating torso makes the hood feel like a small creature.
        let torso = SCNSphere(radius: compact ? 0.30 : 0.36)
        let torsoMat = shell.copy() as! SCNMaterial
        torsoMat.diffuse.contents = UIColor(red: 0.022, green: 0.015, blue: 0.043, alpha: 1)
        torso.materials = [torsoMat]
        let torsoNode = SCNNode(geometry: torso)
        torsoNode.scale = SCNVector3(0.82, 0.88, 0.72)
        torsoNode.position = SCNVector3(0, -0.70, -0.02)
        creature.addChildNode(torsoNode)

        let eyeSocketMat = SCNMaterial()
        eyeSocketMat.diffuse.contents = UIColor(red: 0.065, green: 0.025, blue: 0.13, alpha: 1)
        eyeSocketMat.emission.contents = UIColor(red: 0.14, green: 0.045, blue: 0.30, alpha: 1)
        eyeSocketMat.roughness.contents = 0.3

        for side: Float in [-1, 1] {
            let socket = SCNSphere(radius: compact ? 0.145 : 0.17)
            socket.materials = [eyeSocketMat]
            let socketNode = SCNNode(geometry: socket)
            socketNode.scale = SCNVector3(1.0, 1.18, 0.38)
            socketNode.position = SCNVector3(side * 0.285, 0.28, 0.70)
            creature.addChildNode(socketNode)

            let eye = SCNSphere(radius: compact ? 0.085 : 0.10)
            let eyeMat = SCNMaterial()
            eyeMat.diffuse.contents = UIColor(red: 0.78, green: 0.55, blue: 1, alpha: 1)
            eyeMat.emission.contents = UIColor(red: 0.68, green: 0.34, blue: 1, alpha: 1)
            eyeMat.emission.intensity = 1.6
            eyeMat.roughness.contents = 0.12
            eye.materials = [eyeMat]
            let eyeNode = SCNNode(geometry: eye)
            eyeNode.name = side < 0 ? "leftEye" : "rightEye"
            eyeNode.scale = SCNVector3(0.72, 1.42, 0.42)
            eyeNode.position = SCNVector3(side * 0.285, 0.28, 0.78)
            creature.addChildNode(eyeNode)

            let close = SCNAction.customAction(duration: 0.10) { node, elapsed in
                let p = min(Float(elapsed) / 0.10, 1)
                node.scale.y = 1.42 - 1.34 * p
            }
            let open = SCNAction.customAction(duration: 0.14) { node, elapsed in
                let p = min(Float(elapsed) / 0.14, 1)
                node.scale.y = 0.08 + 1.34 * p
            }
            eyeNode.runAction(.repeatForever(.sequence([
                .wait(duration: Double.random(in: 2.8...4.8)), close, open
            ])))
        }

        let mouth = SCNSphere(radius: 0.035)
        let mouthMat = SCNMaterial()
        mouthMat.diffuse.contents = UIColor(red: 0.62, green: 0.38, blue: 0.95, alpha: 1)
        mouthMat.emission.contents = UIColor(red: 0.30, green: 0.12, blue: 0.60, alpha: 1)
        mouth.materials = [mouthMat]
        let mouthNode = SCNNode(geometry: mouth)
        mouthNode.scale = SCNVector3(1.25, 0.85, 0.55)
        mouthNode.position = SCNVector3(0, -0.02, 0.79)
        creature.addChildNode(mouthNode)

        let halo = SCNTorus(ringRadius: compact ? 0.92 : 1.12, pipeRadius: 0.009)
        let haloMat = SCNMaterial()
        haloMat.diffuse.contents = UIColor(red: 0.58, green: 0.35, blue: 1, alpha: 1)
        haloMat.emission.contents = UIColor(red: 0.32, green: 0.12, blue: 0.75, alpha: 1)
        halo.materials = [haloMat]
        let haloNode = SCNNode(geometry: halo)
        haloNode.eulerAngles.x = .pi * 0.38
        haloNode.position = SCNVector3(0, -0.10, -0.48)
        creature.addChildNode(haloNode)
        haloNode.runAction(.repeatForever(.rotateBy(x: 0.08, y: 0.16, z: 0.55, duration: 20)))

        let float = SCNAction.sequence([
            .moveBy(x: 0, y: 0.075, z: 0, duration: 2.4),
            .moveBy(x: 0, y: -0.15, z: 0, duration: 4.8),
            .moveBy(x: 0, y: 0.075, z: 0, duration: 2.4)
        ])
        creature.runAction(.repeatForever(float))
        creature.runAction(.repeatForever(.sequence([
            .rotateTo(x: 0.025, y: -0.055, z: -0.02, duration: 3.0),
            .rotateTo(x: -0.02, y: 0.055, z: 0.02, duration: 3.0)
        ])))
        return scene
    }
}
