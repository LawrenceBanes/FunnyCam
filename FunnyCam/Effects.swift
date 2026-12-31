import UIKit
import SceneKit
import ARKit

enum Effect: String, CaseIterable, Identifiable {
    case puppy = "Puppy", cat = "Cat", bunny = "Bunny", alien = "Alien"
    case horns = "Devil horns", halo = "Halo", crown = "Crown", hat = "Top hat"
    case glasses = "Glasses", shades = "Shades", monocle = "Monocle", eyes = "Bunny eyes"
    case nose = "Clown nose", mustache = "Mustache", beard = "Beard", blush = "Blush"
    case stars = "Stars", hearts = "Hearts", sweat = "Sweat", tears = "Tears"
    case flower = "Flowers", antenna = "Antenna", cheeks = "Freckles", mouth = "Buck teeth"
    var id: String { rawValue }
    var icon: String {
        switch self {
        case .puppy: return "🐶"
        case .cat: return "🐱"
        case .bunny: return "🐰"
        case .alien: return "👽"
        case .horns: return "😈"
        case .halo: return "😇"
        case .crown: return "👑"
        case .hat: return "🎩"
        case .glasses: return "👓"
        case .shades: return "🕶️"
        case .monocle: return "🧐"
        case .eyes: return "👀"
        case .nose: return "🔴"
        case .mustache: return "🥸"
        case .beard: return "🧔"
        case .blush: return "😊"
        case .stars: return "⭐"
        case .hearts: return "💗"
        case .sweat: return "💦"
        case .tears: return "😭"
        case .flower: return "🌸"
        case .antenna: return "📡"
        case .cheeks: return "✨"
        case .mouth: return "🦷"
        }
    }
}

private func sticker(_ text: String, width: CGFloat, at p: SCNVector3, in parent: SCNNode) {
    let size = CGSize(width: 256, height: 256)
    let image = UIGraphicsImageRenderer(size: size).image { _ in
        let s = text as NSString
        var font = UIFont.systemFont(ofSize: 190)
        var attrs: [NSAttributedString.Key: Any] = [.font: font]
        var bounds = s.size(withAttributes: attrs)
        while bounds.width > 240 || bounds.height > 240 {
            font = UIFont.systemFont(ofSize: font.pointSize - 2)
            attrs[.font] = font
            bounds = s.size(withAttributes: attrs)
        }
        s.draw(at: CGPoint(x: (256-bounds.width)/2, y: (256-bounds.height)/2), withAttributes: attrs)
    }
    let plane = SCNPlane(width: width, height: width)
    plane.firstMaterial?.diffuse.contents = image
    plane.firstMaterial?.lightingModel = .constant
    plane.firstMaterial?.isDoubleSided = true
    plane.firstMaterial?.writesToDepthBuffer = false
    let node = SCNNode(geometry: plane)
    node.position = p
    parent.addChildNode(node)
}

func addEffect(_ effect: Effect, to parent: SCNNode, leftEye: SCNVector3, rightEye: SCNVector3) {
    func put(_ s: String, _ w: CGFloat, _ x: Float, _ y: Float, _ z: Float = 0.065) {
        sticker(s, width: w, at: SCNVector3(x,y,z), in: parent)
    }
    func solid(_ geometry: SCNGeometry, _ color: UIColor, _ p: SCNVector3,
               scale: SCNVector3 = SCNVector3(1,1,1), tilt: Float = 0) {
        geometry.firstMaterial?.diffuse.contents = color
        let node = SCNNode(geometry: geometry)
        node.position = p
        node.scale = scale
        node.eulerAngles.z = tilt
        if geometry is SCNTorus { node.eulerAngles.x = .pi / 2 }
        parent.addChildNode(node)
    }
    func ball(_ radius: CGFloat, _ color: UIColor, _ x: Float, _ y: Float, _ z: Float,
              _ scale: SCNVector3, _ tilt: Float = 0) {
        solid(SCNSphere(radius: radius), color, SCNVector3(x,y,z), scale: scale, tilt: tilt)
    }
    let brown = UIColor(red: 0.48, green: 0.25, blue: 0.12, alpha: 1)
    switch effect {
    case .puppy:
        ball(0.025, .black, 0, -0.018, 0.083, SCNVector3(0.8,0.55,0.7))
        ball(0.025, brown, -0.075, 0.015, 0.07, SCNVector3(0.65,1.8,0.5), -0.2)
        ball(0.025, brown, 0.075, 0.015, 0.07, SCNVector3(0.65,1.8,0.5), 0.2)
    case .cat:
        for x in [Float(-0.052), Float(0.052)] {
            solid(SCNCone(topRadius: 0, bottomRadius: 0.024, height: 0.052), .systemOrange,
                  SCNVector3(x,0.085,0.07))
        }
        ball(0.012, .systemPink, 0, -0.018, 0.082, SCNVector3(1,0.7,0.6))
    case .bunny:
        for x in [Float(-0.035), Float(0.035)] {
            let tilt: Float = x < 0 ? 0.18 : -0.18
            ball(0.022, .white, x, 0.12, 0.07, SCNVector3(0.8,3.0,0.5), tilt)
            ball(0.015, .systemPink, x, 0.12, 0.082, SCNVector3(0.7,3.4,0.3), tilt)
        }
        ball(0.011, .systemPink, 0, -0.018, 0.083, SCNVector3(1,0.6,0.7))
    case .alien:
        sticker("👽", width: 0.054, at: SCNVector3(leftEye.x,leftEye.y,leftEye.z+0.025), in: parent)
        sticker("👽", width: 0.054, at: SCNVector3(rightEye.x,rightEye.y,rightEye.z+0.025), in: parent)
    case .horns:
        put("😈", 0.048, -0.054, 0.083); put("😈", 0.048, 0.054, 0.083)
    case .halo:
        let ring = SCNTorus(ringRadius: 0.045, pipeRadius: 0.004)
        solid(ring, .systemYellow, SCNVector3(0,0.105,0.07), scale: SCNVector3(1,1,0.7))
    case .crown: put("👑", 0.085, 0, 0.085)
    case .hat: put("🎩", 0.095, 0, 0.09)
    case .glasses:
        for eye in [leftEye, rightEye] {
            solid(SCNTorus(ringRadius: 0.023, pipeRadius: 0.0025), .black,
                  SCNVector3(eye.x,eye.y,eye.z+0.024), scale: SCNVector3(1,1,1))
        }
        ball(0.008, .black, 0, 0.012, 0.079, SCNVector3(1,0.3,0.3))
    case .shades: put("🕶️", 0.115, 0, 0.015)
    case .monocle: put("🧐", 0.052, 0.035, 0.013)
    case .eyes:
        sticker("👁️", width: 0.043, at: SCNVector3(leftEye.x,leftEye.y,leftEye.z+0.025), in: parent)
        sticker("👁️", width: 0.043, at: SCNVector3(rightEye.x,rightEye.y,rightEye.z+0.025), in: parent)
    case .nose:
        ball(0.019, .systemRed, 0, -0.017, 0.085, SCNVector3(1,0.9,0.85))
    case .mustache:
        ball(0.019, brown, -0.019, -0.035, 0.078, SCNVector3(1.3,0.48,0.4), 0.25)
        ball(0.019, brown, 0.019, -0.035, 0.078, SCNVector3(1.3,0.48,0.4), -0.25)
    case .beard: put("🧔", 0.075, 0, -0.074)
    case .blush:
        put("🌸", 0.032, -0.049, -0.026); put("🌸", 0.032, 0.049, -0.026)
    case .stars:
        put("⭐", 0.035, -0.082, 0.027); put("⭐", 0.035, 0.082, 0.027)
    case .hearts:
        put("💗", 0.033, -0.057, -0.04); put("💗", 0.033, 0.057, -0.04)
    case .sweat: put("💦", 0.04, -0.064, 0.055)
    case .tears:
        put("💧", 0.03, -0.032, -0.014); put("💧", 0.03, 0.032, -0.014)
    case .flower:
        put("🌸", 0.044, -0.068, 0.066); put("🌼", 0.044, 0.068, 0.066)
    case .antenna:
        put("📡", 0.05, -0.04, 0.108); put("📡", 0.05, 0.04, 0.108)
    case .cheeks:
        put("✨", 0.036, -0.049, -0.027); put("✨", 0.036, 0.049, -0.027)
    case .mouth: put("🦷", 0.042, 0, -0.049)
    }
}
