//
//  PickView.swift
//  PlatePace
//
//  Created by leuco on 2025/6/30.
//

import SwiftUI

struct PickView: View {
    let name: String
    @Binding var value: Int
    
    var body: some View {
        VStack {
            Text("\(name): \(value)")
                .font(.title2)
                .padding()

            Picker(name, selection: $value) {
                ForEach(1...50, id: \.self) { count in
                    Text("\(count)").tag(count)
                }
            }
            .pickerStyle(.wheel)
            .frame(height: 100)
        }
    }
}

#Preview {
}
