//
//  ModePage.swift
//  PlatePace
//
//  Created by leuco on 2025/6/29.
//

import SwiftUI

struct ModePage: View {
    @State private var modes: [String] = ["Salad", "Pasta", "Rice", "Pizza"]
    @State private var modeToAdd = ""
    
    var body: some View {
        VStack {
            List {
                ForEach(modes, id: \.description) { mode in
                    Text(mode)
                }
            }
            
            TextField("Add Mode", text: $modeToAdd)
            .onSubmit {
                if !modeToAdd.isEmpty {
                    modes.append(modeToAdd)
                    modeToAdd = ""
                }
            }
        }
        .padding()
    }
}

#Preview {
    ModePage()
}
