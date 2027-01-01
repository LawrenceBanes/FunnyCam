import SwiftUI
import SCSDKCameraKit
import SCSDKCameraKitReferenceUI

struct CameraScreen: View {
    @AppStorage("demoGroup") private var group = ""
    @State private var token = LocalToken.read()
    @State private var showingCamera = false
    @State private var storageWarning = false
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Demo Lens Group ID", text: $group)
                    SecureField("Staging API Token", text: $token)
                } header: {
                    Text("Snap Camera Kit • iOS")
                } footer: {
                    Text("Copy both values from My Lenses. The token stays in this device’s Keychain. Staging uses a watermark and needs internet to fetch Lenses.")
                }
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                Section {
                    Button("Open camera", systemImage: "camera.fill") {
                        group = group.trimmingCharacters(in: .whitespacesAndNewlines)
                        token = token.trimmingCharacters(in: .whitespacesAndNewlines)
                        if LocalToken.save(token) { showingCamera = true }
                        else { storageWarning = true }
                    }
                    .disabled([group,token].contains { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || $0.contains("…") || $0.contains("...") })
                    Button("Forget setup", role: .destructive) {
                        LocalToken.clear()
                        token = ""
                        group = ""
                    }
                } footer: {
                    Text("Adult testing only. Complete Snap’s under-13 setup before children use this integration.")
                }
            }
            .navigationTitle("FunnyCam")
            .alert("Keychain unavailable", isPresented: $storageWarning) {
                Button("Continue this time") { showingCamera = true }
                Button("Cancel", role: .cancel) {}
            } message: { Text("The token could not be saved on this device.") }
            .fullScreenCover(isPresented: $showingCamera) {
                SnapCamera(token: token, group: group)
                    .ignoresSafeArea()
                    .overlay(alignment: .topLeading) {
                        Button { showingCamera = false } label: {
                            Image(systemName: "gearshape.fill").padding(12)
                                .background(.black.opacity(0.65), in: Circle())
                        }.foregroundStyle(.white).padding(8).accessibilityLabel("Camera setup")
                    }
            }
        }
    }
}

private struct SnapCamera: UIViewControllerRepresentable {
    let token: String
    let group: String

    func makeUIViewController(context: Context) -> CameraViewController {
        let controller = CameraController(sessionConfig: SessionConfig(apiToken: token))
        controller.groupIDs = [group]
        return CameraViewController(cameraController: controller)
    }

    func updateUIViewController(_ viewController: CameraViewController, context: Context) {}
}
