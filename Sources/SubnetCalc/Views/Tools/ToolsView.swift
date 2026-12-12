// ToolsView.swift
import SwiftUI
import NetworkCalcKit

struct ToolsView: View {
    @StateObject private var viewModel = ToolsViewModel()
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Ping Sweep Section
                Section(header: Text("Ping Sweep")
                    .font(.headline)
                    .foregroundColor(.blue)) {
                    if viewModel.isScanning {
                        VStack(spacing: 8) {
                            ProgressView(value: viewModel.scanProgress, total: 100, description: "Scanning hosts…")
                                .frame(maxWidth: .infinity)
                            Text("Found \(viewModel.pingResults.count) reachable hosts")
                                .font(.caption)
                                .foregroundColor(.green)
                        }
                        .padding()
                }
                
                // Results List
                if !viewModel.pingResults.isEmpty {
                    List(viewModel.pingResults) { result in
                        HStack {
                            Text(result.ip)
                                .font(.headline)
                            Spacer()
                            Text("\(result.hostname ?? "")")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .listStyle(.insetGrouped)
                    .frame(height: min(200, CGFloat(viewModel.pingResults.count) * 44))
                }
                
                // Controls
                HStack(spacing: 12) {
                    Button(action: { Task { await viewModel.startScan() } }) {
                        Label("Start Scan", systemImage: "play.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    
                    Button(action: { viewModel.cancelScan() }) {
                        Label("Cancel", systemImage: "stop.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }
                .padding()
            }
        }
        .refreshable {
            await viewModel.startScan()
        }
    }
}
