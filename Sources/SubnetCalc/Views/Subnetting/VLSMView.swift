// VLSMView.swift
import SwiftUI
import NetworkCalcKit

struct VLSMView: View {
    @StateObject private var viewModel = VLSMViewModel()
    
    var body: some View {
        VStack(spacing: 16) {
            Text("VLSM — Variable Length Subnet Mask")
                .font(.headline)
                .padding(.bottom, 8)
            
            // Requirements list
            List(viewModel.requirements) { req in
                HStack {
                    Text(req.name)
                        .frame(width: 80, alignment: .leading)
                    Text("\(req.hosts) hosts")
                        .foregroundColor(.secondary)
                    Spacer()
                    Button(action: { viewModel.removeRequirement(at: req.id) }) {
                        Image(systemName: "minus.circle.fill")
                            .foregroundColor(.red)
                    }
                }
            }
            .listStyle(.inset)
            
            // Add requirement
            HStack {
                TextField("Name", text: $viewModel.newName)
                    .textFieldStyle(.roundedBorder)
                TextField("Hosts", text: $viewModel.newHosts)
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.numberPad)
                Button(action: viewModel.addRequirement) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                }
            }
            .padding()
            
            // Calculate button
            Button(action: { Task { await viewModel.calculate() } }) {
                Label("Calculate Subnets", systemImage: "arrow.right.circle")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .padding()
            
            // Results
            if !viewModel.results.isEmpty {
                Section(header: Text("Results")) {
                    ForEach(viewModel.results) { alloc in
                        HStack {
                            Text(alloc.name)
                                .fontWeight(.bold)
                            Spacer()
                            Text(alloc.networkAddress)
                            Text("/\(alloc.prefixLength)")
                                .font(.caption)
                        }
                    }
                }
            }
        }
        .padding()
    }
}
