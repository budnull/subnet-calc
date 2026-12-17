import SwiftUI
import NetworkCalcKit

struct SubnetAllocationMapView: View {
    let allocations: [SubnetAllocation]
    let parentNetwork: IPv4Address
    let parentPrefixLength: Int
    
    private let palette: [Color] = [
        .blue, .green, .orange, .purple, .pink,
        .teal, .indigo, .mint, .red, .cyan
    ]
    
    private struct Segment: Identifiable {
        let id = UUID()
        let start: UInt64
        let end: UInt64
        let color: Color
        let isFree: Bool
        var size: UInt64 { end - start + 1 }
    }
    
    private var totalAddresses: UInt64 {
        UInt64(1) << (32 - parentPrefixLength)
    }
    
    private var usedAddresses: UInt64 {
        allocations.reduce(0) { $0 + $1.totalAddresses }
    }
    
    private var freeAddresses: UInt64 {
        totalAddresses > usedAddresses ? totalAddresses - usedAddresses : 0
    }
    
    private var segments: [Segment] {
        let parentStart = UInt64(parentNetwork.rawValue)
        let parentEnd = parentStart + totalAddresses - 1
        let sorted = allocations.sorted { $0.networkAddress.rawValue < $1.networkAddress.rawValue }
        
        var colorByID: [UUID: Color] = [:]
        for (index, alloc) in allocations.enumerated() {
            colorByID[alloc.id] = palette[index % palette.count]
        }
        
        var result: [Segment] = []
        var cursor = parentStart
        for alloc in sorted {
            let start = UInt64(alloc.networkAddress.rawValue)
            let end = UInt64(alloc.broadcastAddress.rawValue)
            if start > cursor {
                result.append(Segment(
                    start: cursor,
                    end: start - 1,
                    color: Color.secondary.opacity(0.25),
                    isFree: true
                ))
            }
            if end >= cursor {
                result.append(Segment(
                    start: start,
                    end: end,
                    color: colorByID[alloc.id] ?? .blue,
                    isFree: false
                ))
                cursor = end + 1
            }
        }
        if cursor <= parentEnd {
            result.append(Segment(
                start: cursor,
                end: parentEnd,
                color: Color.secondary.opacity(0.25),
                isFree: true
            ))
        }
        return result
    }
    
    private func formatted(_ value: UInt64) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }
    
    private func segmentWidth(_ seg: Segment, available: CGFloat) -> CGFloat {
        let fraction = Double(seg.size) / Double(totalAddresses)
        return max(1.5, CGFloat(fraction) * available)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Address Space Map")
                    .font(.headline)
                Spacer()
                Text("\(parentNetwork.description)/\(parentPrefixLength)")
                    .font(.system(.caption, design: .monospaced))
                    .foregroundColor(.secondary)
            }
            
            GeometryReader { geo in
                HStack(spacing: 0) {
                    ForEach(segments) { seg in
                        Rectangle()
                            .fill(seg.color)
                            .frame(width: segmentWidth(seg, available: geo.size.width))
                    }
                }
            }
            .frame(height: 26)
            .clipShape(RoundedRectangle(cornerRadius: 4))
            
            HStack(spacing: 16) {
                HStack(spacing: 4) {
                    Circle().fill(Color.accentColor).frame(width: 8, height: 8)
                    Text("Used: \(formatted(usedAddresses))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                HStack(spacing: 4) {
                    Circle().fill(Color.secondary.opacity(0.35)).frame(width: 8, height: 8)
                    Text("Free: \(formatted(freeAddresses))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Text("\(formatted(totalAddresses)) total")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 240), alignment: .leading)],
                      alignment: .leading, spacing: 6) {
                ForEach(Array(allocations.enumerated()), id: \.element.id) { index, alloc in
                    HStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(palette[index % palette.count])
                            .frame(width: 12, height: 12)
                        Text(alloc.name)
                            .font(.caption)
                            .lineLimit(1)
                        Text("\(alloc.networkAddress.description)/\(alloc.prefixLength)")
                            .font(.system(.caption, design: .monospaced))
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                        Spacer(minLength: 0)
                    }
                }
            }
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
    }
}