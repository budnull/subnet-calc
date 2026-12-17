import SwiftUI
import NetworkCalcKit

class IPv6ViewModel: ObservableObject {
    @Published var input: String = ""
    @Published var result: IPv6SubnetResult?
    @Published var errorMessage: String?
    
    // IPv6 Tools (MAC → EUI-64 / link-local)
    @Published var macInput: String = ""
    @Published var eui64Result: String?
    @Published var linkLocalResult: String?
    @Published var macError: String?
    
    func calculate() {
        errorMessage = nil
        do {
            let res = try IPv6Calculator.calculate(input: input)
            result = res
            HistoryService.shared.add(entry: HistoryEntry(id: UUID(), date: Date(), type: "IPv6", input: input, summary: res.networkPrefix.description))
        } catch {
            if let netErr = error as? NetworkError {
                errorMessage = netErr.localizedDescription
            } else {
                errorMessage = error.localizedDescription
            }
        }
    }
    
    func calculateFromMAC() {
        macError = nil
        eui64Result = nil
        linkLocalResult = nil
        do {
            eui64Result = try IPv6Tools.eui64String(fromMAC: macInput)
            linkLocalResult = try IPv6Tools.linkLocalAddress(fromMAC: macInput).compressedString
        } catch {
            if let netErr = error as? NetworkError {
                macError = netErr.localizedDescription
            } else {
                macError = error.localizedDescription
            }
        }
    }
    
    func clear() {
        input = ""
        result = nil
        errorMessage = nil
    }
    
    func clearMAC() {
        macInput = ""
        eui64Result = nil
        linkLocalResult = nil
        macError = nil
    }
    
    func resultAsText() -> String {
        guard let r = result else { return "" }
        return """
        Network Prefix: \(r.networkPrefix)
        First Address: \(r.firstAddress)
        Last Address: \(r.lastAddress)
        Total Addresses: \(r.totalAddresses)
        """
    }
    
    func resultAsCSV() -> String {
        guard let r = result else { return "" }
        return """
        Field,Value
        Network Prefix,\(r.networkPrefix)
        First Address,\(r.firstAddress)
        Last Address,\(r.lastAddress)
        Total Addresses,\(r.totalAddresses)
        """
    }
}