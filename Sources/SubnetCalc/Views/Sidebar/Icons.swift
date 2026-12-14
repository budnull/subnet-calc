// Icons.swift — Simple icon representations for sidebar items
import SwiftUI

enum SidebarIcon: String, CaseIterable {
    case subnet = "network"
    case vlsm = "chart.bar"
    case supernet = "arrow.left.and.right.horizontal.square"
    case tools = "hammer"
    case help = "questionmark.circle"
    case settings = "gearshape"
    
    var systemName: String { "sf Symbols/\(rawValue)" }
    
    var color: Color {
        switch self {
        case .subnet: return .blue
        case .vlsm: return .green
        case .supernet: return .orange
        case .tools: return .purple
        case .help: return .gray
        case .settings: return .secondary
        }
    }
}