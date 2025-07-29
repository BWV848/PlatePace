//
//  ModePage.swift
//  PlatePace
//
//  Created by leuco on 2025/6/29.
//

import SwiftUI
import SwiftData

struct ModePage: View {
    @Environment(\.modelContext) private var context
    @Query var modes: [ChewingMode]
    @EnvironmentObject var settings: ChewingParameters
    
    @Binding var selectedModeName: String?
    @Binding var selectedTab: Int
        
    var body: some View {
        NavigationView {
            VStack {
                List {
                    ForEach(modes, id: \.self) { mode in
                        Button {
                            settings.numberOfChews = mode.numberOfChews
                            settings.chewSpeed = mode.chewSpeed
                            settings.intervalBetweenBites = mode.intervalBetweenBites
                            selectedModeName = mode.name
                            selectedTab = 0
                        } label: {
                            VStack(alignment: .leading) {
                                Text(mode.name).bold()
                                Text("Chews: \(mode.numberOfChews), Speed: \(mode.chewSpeed), Interval: \(mode.intervalBetweenBites)s")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .onDelete(perform: deleteModes)
                }
                .padding()
                .navigationTitle("Modes")
            }
            .toolbar {
                EditButton()
            }
        }
    }
    
    private func deleteModes(at offsets: IndexSet) {
        for index in offsets {
            let mode = modes[index]
            context.delete(mode)
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: ChewingMode.self, configurations: config)
    
    let testMode = ChewingMode(name: "Test Mode", numberOfChews: 20, chewSpeed: 20, intervalBetweenBites: 5)
    container.mainContext.insert(testMode)
    
    return ModePage(
        selectedModeName: .constant(nil),
        selectedTab: .constant(0)
    )
    .modelContainer(container)
    .environmentObject(ChewingParameters())
}
