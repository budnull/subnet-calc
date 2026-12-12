// ProgressView.swift
import SwiftUI

struct ProgressView: View {
    let value: Double
    let total: Double
    let description: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(description)
                .font(.caption)
                .foregroundColor(.secondary)
            ZStack {
                Rectangle()
                    .fill(Color.gray.opacity(0.2))
                    .frame(height: 8)
                    .cornerRadius(4)
                Rectangle()
                    .fill(Color.blue)
                    .frame(width: max(0, value / total * UIScreen.main.bounds.width * 0.6), height: 8)
                    .cornerRadius(4)
            }
            Text(String(format: "%.1f%%", min(100, value / total * 100)))
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding(.horizontal)
    }
}
