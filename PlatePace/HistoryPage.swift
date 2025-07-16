//
//  HistoryPage.swift
//  PlatePace
//
//  Created by leuco on 2025/6/29.
//

import SwiftUI
import SwiftData

struct HistoryPage: View {
    @Environment(\.modelContext) private var modelContext
    @Query var records: [Record]

    var body: some View {
        NavigationView {
            VStack{
                List(records.reversed()) { record in
                    VStack(alignment: .leading) {
                        Text("Date: \(record.date.formatted(date: .abbreviated, time: .shortened))")
                        Text("Duration: \(formatTime(record.duration))")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                }
                .navigationTitle("History")
                
                Button(role: .destructive) {
                    for record in records {
                        modelContext.delete(record)
                    }
                } label: {
                    Text("Clear All History")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(8)
                        .padding([.horizontal, .top])
                }
                
            }
        }
    }

    func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        let fraction = Int((time - floor(time)) * 100)
        return String(format: "%02d:%02d.%02d", minutes, seconds, fraction)
    }
}

#Preview {
    HistoryPage()
}
