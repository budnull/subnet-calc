import SwiftUI
import NetworkCalcKit

struct IPv6View: View {
    @StateObject private var viewModel = IPv6ViewModel()
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("IPv6")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                HStack {
                    TextField("e.g., 2001:db8::1/48", text: $viewModel.input)
                        .textFieldStyle(.roundedBorder)
                        .onSubmit { viewModel.calculate() }
                    
                    Button("Calculate") { viewModel.calculate() }
                        .keyboardShortcut(.return, modifiers: .command)
                    
                    Button("Clear") { viewModel.clear() }
                }
                
                if let error = viewModel.errorMessage {
                    ErrorBanner(message: error)
                }
                
                if let result = viewModel.result {
                    GroupBox("Results") {
                        VStack(spacing: 0) {
                            ResultRow(label: "Network Prefix", value: result.networkPrefix.description)
                            Divider()
                            ResultRow(label: "First Address", value: result.firstAddress.description)
                            Divider()
                            ResultRow(label: "Last Address", value: result.lastAddress.description)
                            Divider()
                            ResultRow(label: "Expanded Form", value: result.inputAddress.expandedString)
                            Divider()
                            ResultRow(label: "Compressed Form", value: result.inputAddress.compressedString)
                            Divider()
                            ResultRow(label: "Total Addresses", value: result.totalAddresses)
                            Divider()
                            ResultRow(label: "Reverse DNS", value: IPv6Tools.reverseDNS(result.inputAddress))
                        }
                        .padding()
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Address Types")
                            .font(.headline)
                        ForEach(IPv6Tools.addressTypes(of: result.inputAddress), id: \.self) { type in
                            Text(type.rawValue)
                                .font(.subheadline)
                                .padding(4)
                                .background(Color(.lightGray).opacity(0.2))
                                .cornerRadius(4)
                        }
                    }
                    .padding()
                    .background(Color(NSColor.controlBackgroundColor))
                    .cornerRadius(8)
                    
                    HStack {
                        Spacer()
                        ExportButton(textContent: viewModel.resultAsText(), csvContent: viewModel.resultAsCSV())
                    }
                }
                
                GroupBox("IPv6 Tools") {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Generate an EUI-64 interface ID and link-local address from a MAC address.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        HStack {
                            TextField("MAC Address (e.g., 00:1A:2B:3C:4D:5E)", text: $viewModel.macInput)
                                .textFieldStyle(.roundedBorder)
                                .onSubmit { viewModel.calculateFromMAC() }
                            Button("Generate") { viewModel.calculateFromMAC() }
                            Button("Clear") { viewModel.clearMAC() }
                        }
                        
                        if let error = viewModel.macError {
                            ErrorBanner(message: error)
                        }
                        
                        if viewModel.eui64Result != nil || viewModel.linkLocalResult != nil {
                            VStack(spacing: 0) {
                                if let eui = viewModel.eui64Result {
                                    ResultRow(label: "EUI-64 Interface ID", value: eui)
                                }
                                if let ll = viewModel.linkLocalResult {
                                    Divider()
                                    ResultRow(label: "Link-Local Address", value: ll)
                                }
                            }
                            .padding()
                            .background(Color(NSColor.controlBackgroundColor))
                            .cornerRadius(8)
                        }
                    }
                    .padding(8)
                }
                
                Spacer()
            }
            .padding()
        }
    }
}