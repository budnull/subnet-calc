// HelpView.swift (simplified version)
import SwiftUI

struct HelpView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("SubnetCalc 1.0.2 — Quick Start")
                    .font(.title2)
                    .fontWeight(.bold)
                
                // English section
                Section(header: Text("English")) {
                    Text("""
                    **Subnet Calculator**
                    Enter an IP address and prefix length to calculate subnet mask, network address, broadcast, and usable hosts.
                    
                    **Ping Sweep**
                    Scan your local network for reachable hosts. Results show IP, hostname (if resolved), and status.
                    """)
                    .font(.body)
                }
                
                // Italian section
                Section(header: Text("Italiano")) {
                    Text("""
                    **Calcolatore di Subnet**
                    Inserisci un indirizzo IP e una lunghezza di prefisso per calcolare maschera, rete, broadcast e host utilizzabili.
                    
                    **Scansione Ping**
                    Scansiona la rete locale per trovare host raggiungibili. I risultati mostrano IP, hostname (se risolto) e stato.
                    """)
                    .font(.body)
                }
                
                // Quick actions
                HStack {
                    Button(action: { openURL(URL(string: "https://github.com/budnull/subnet-calc/releases/tag/v1.0.2")!) }) {
                        Label("Download Latest", systemImage: "arrow.down.circle")
                    }
                    .buttonStyle(.borderedProminent)
                    
                    Button(action: { openURL(URL(string: "https://github.com/budnull/subnet-calc")!) }) {
                        Label("GitHub Repo", systemImage: "chevron.left")
                    }
                    .buttonStyle(.bordered)
                }
                .padding()
            }
            .padding()
        }
    }
}
