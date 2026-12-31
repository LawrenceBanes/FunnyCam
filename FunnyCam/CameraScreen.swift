import SwiftUI
import ARKit
import Photos

struct CameraScreen: View {
    @State private var selected: Set<Effect> = []
    @State private var camera = CameraController()
    @State private var status = ""

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if ARFaceTrackingConfiguration.isSupported {
                FaceCamera(controller: camera, effects: selected)
                    .ignoresSafeArea()
                VStack {
                    HStack {
                        Text("FunnyCam").font(.headline)
                        Spacer()
                        Button("Clear") { selected.removeAll() }
                            .disabled(selected.isEmpty)
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    Spacer()
                    if !status.isEmpty {
                        Text(status).font(.caption).padding(8)
                            .background(.ultraThinMaterial, in: Capsule())
                    }
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(Effect.allCases) { effect in
                                Button {
                                    if selected.contains(effect) { selected.remove(effect) }
                                    else { selected.insert(effect) }
                                } label: {
                                    VStack(spacing: 4) {
                                        Text(effect.icon).font(.system(size: 29))
                                        Text(effect.rawValue).font(.caption2)
                                    }
                                    .frame(width: 72, height: 62)
                                    .background(selected.contains(effect) ? Color.purple : Color.black.opacity(0.55),
                                                in: RoundedRectangle(cornerRadius: 14))
                                    .overlay(RoundedRectangle(cornerRadius: 14)
                                        .stroke(selected.contains(effect) ? Color.white : .clear, lineWidth: 2))
                                }
                                .foregroundStyle(.white)
                                .accessibilityAddTraits(selected.contains(effect) ? .isSelected : [])
                            }
                        }.padding(.horizontal)
                    }
                    Button {
                        camera.takePhoto { image in
                            guard let image else { status = "Camera not ready"; return }
                            save(image)
                        }
                    } label: {
                        Circle().fill(.white).frame(width: 60, height: 60)
                            .padding(5)
                            .overlay(Circle().stroke(.white, lineWidth: 2))
                    }
                    .accessibilityLabel("Take photo")
                    .padding(.bottom, 12)
                }
            } else {
                Text("Face tracking is unavailable on this device.")
                    .foregroundStyle(.white).padding()
            }
        }
        .preferredColorScheme(.dark)
    }

    private func save(_ image: UIImage) {
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { permission in
            guard permission == .authorized || permission == .limited else {
                DispatchQueue.main.async { status = "Photos access denied" }
                return
            }
            PHPhotoLibrary.shared().performChanges({
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            }) { success, _ in
                DispatchQueue.main.async { status = success ? "Saved to Photos" : "Could not save photo" }
            }
        }
    }
}

final class CameraController {
    weak var view: ARSCNView?
    func takePhoto(_ completion: @escaping (UIImage?) -> Void) {
        guard let view, view.session.currentFrame != nil else { completion(nil); return }
        completion(view.snapshot())
    }
}

struct FaceCamera: UIViewRepresentable {
    let controller: CameraController
    let effects: Set<Effect>

    func makeCoordinator() -> Coordinator { Coordinator() }
    func makeUIView(context: Context) -> ARSCNView {
        let view = ARSCNView(frame: .zero)
        view.delegate = context.coordinator
        view.automaticallyUpdatesLighting = false
        view.scene = SCNScene()
        context.coordinator.view = view
        context.coordinator.effects = effects
        controller.view = view
        view.session.run(ARFaceTrackingConfiguration())
        return view
    }

    func updateUIView(_ view: ARSCNView, context: Context) {
        if context.coordinator.effects != effects {
            context.coordinator.effects = effects
            context.coordinator.refresh()
        }
    }

    static func dismantleUIView(_ view: ARSCNView, coordinator: Coordinator) {
        view.session.pause()
        view.delegate = nil
    }

    final class Coordinator: NSObject, ARSCNViewDelegate {
        weak var view: ARSCNView?
        var effects: Set<Effect> = []
        private let overlayName = "funny-overlay"

        func renderer(_ renderer: SCNSceneRenderer, didAdd node: SCNNode, for anchor: ARAnchor) {
            guard anchor is ARFaceAnchor else { return }
            DispatchQueue.main.async { [weak self] in self?.refresh() }
        }

        func refresh() {
            guard let view, let face = view.session.currentFrame?.anchors.compactMap({ $0 as? ARFaceAnchor }).first,
                  let node = view.node(for: face) else { return }
            node.childNode(withName: overlayName, recursively: false)?.removeFromParentNode()
            let overlay = SCNNode()
            overlay.name = overlayName
            let l = face.leftEyeTransform.columns.3
            let r = face.rightEyeTransform.columns.3
            for effect in Effect.allCases where effects.contains(effect) {
                addEffect(effect, to: overlay, leftEye: SCNVector3(l.x,l.y,l.z),
                          rightEye: SCNVector3(r.x,r.y,r.z))
            }
            node.addChildNode(overlay)
        }
    }
}
