import Foundation

struct DemoNovelDescriptor: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let resourceName: String

    static let all: [DemoNovelDescriptor] = [
        DemoNovelDescriptor(
            id: "product_launch",
            title: "Product Launch Demo",
            subtitle: "A short branching scene focused on pacing, choices, and timeline visualization.",
            resourceName: "novel"
        ),
        DemoNovelDescriptor(
            id: "creative_studio",
            title: "Creative Studio Demo",
            subtitle: "A second sample script that shows a different tone and branch structure.",
            resourceName: "creative_studio_demo"
        )
    ]

    static let defaultDemo = all[0]

    static func resolve(id: String?) -> DemoNovelDescriptor {
        guard let id, let match = all.first(where: { $0.id == id }) else {
            return defaultDemo
        }
        return match
    }
}
