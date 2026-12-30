import Foundation

struct RoadmapItem: Identifiable {
    let id = UUID()
    let priority: Int
    let title: String
    let category: String
    let detail: String
    let action: String
}

struct DeviceInfo: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let principle: String
    let faults: [String]
    let checks: [String]
    let safety: String
}

struct StudyQuestion: Identifiable {
    let id = UUID()
    let subject: String
    let question: String
    let tactic: String
    let answer: String
}
