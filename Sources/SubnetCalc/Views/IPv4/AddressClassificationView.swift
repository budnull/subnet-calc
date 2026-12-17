import SwiftUI
import NetworkCalcKit

struct AddressClassificationView: View {
    let result: IPv4SubnetResult
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Address Classification")
                .font(.headline)
            
            ForEach(result.addressTypes, id: \.self) { type in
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
    }
}