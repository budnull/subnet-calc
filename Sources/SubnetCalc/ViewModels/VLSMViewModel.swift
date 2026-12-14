// VLSMViewModel.swift
import Foundation
import NetworkCalcKit

@MainActor
class VLSMViewModel: ObservableObject {
    @Published var requirements: [(name: String, hosts: Int)] = []
    @Published var newName: String = ""
    @Published var newHosts: String = ""
    @Published var results: [SubnetAllocation] = []
    @Published var errorMessage: String? = nil
    
    private let minHosts = 2
    
    func addRequirement() {
        guard let hosts = Int(newHosts), hosts >= minHosts else {
            errorMessage = "Hosts must be at least \(minHosts)"
            return
        }
        let name = newName.isEmpty ? "Subnet \(requirements.count + 1)" : newName
        requirements.append((name: name, hosts: hosts))
        newName = ""
        newHosts = ""
        errorMessage = nil
    }
    
    func removeRequirement(at id: UUID) {
        requirements.removeAll { $0.name == id.uuidString }
    }
    
    func calculate() async {
        guard !requirements.isEmpty else {
            errorMessage = "Add at least one requirement"
            return
        }
        
        let totalHosts = requirements.reduce(0) { $0 + $1.hosts }
        let startIP = try! IPv4Address(string: "0.0.0.0")
        
        do {
            let allocations = try SubnettingCalculator.divideVLSM(
                network: startIP,
                prefixLength: 0,
                requirements: requirements
            )
            await MainActor.run {
                results = allocations
                errorMessage = nil
            }
        } catch {
            await MainActor.run {
                errorMessage = "\(error.localizedDescription)"
            }
        }
    }
}
