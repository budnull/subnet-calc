// NavigationItem.swift
import Foundation
import SwiftUI

enum NavigationItem: String, CaseIterable, Identifiable {
    case subnetting
    case vlsm
    case supernetting
    case tools
    case help
    case settings
    
    var id: Self { self }
    
    var localizedName: LocalizedStringKey {
        switch self {
        case .subnetting: return .sidebarSubnetting
        case .vlsm: return .sidebarVLSM
        case .supernetting: return .sidebarSupernetting
        case .tools: return .sidebarTools
        case .help: return .sidebarHelp
        case .settings: return .sidebarSettings
        }
    }
    
    var icon: String {
        switch self {
        case .subnetting: return "network"
        case .vlsm: return "chart.bar"
        case .supernetting: return "arrow.left.and.right.horizontal.square"
        case .tools: return "hammer"
        case .help: return "questionmark.circle"
        case .settings: return "gearshape"
        }
    }
    
    var destination: some View {
        switch self {
        case .subnetting: return AnyView(SubnettingView())
        case .vlsm: return AnyView(VLSMView())
        case .supernetting: return AnyView(SupernettingView())
        case .tools: return AnyView(ToolsView())
        case .help: return AnyView(HelpView())
        case .settings: return AnyView(SettingsView())
        }
    }
}