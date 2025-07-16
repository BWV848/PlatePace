//
//  SettingsPage.swift
//  PlatePace
//
//  Created by leuco on 2025/6/29.
//

import SwiftUI

struct SettingsPage: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink(destination: HealthDetailsView()) {
                        Text("Health Details")
                    }
                }
            }
            .navigationTitle("Settings")
            .listStyle(.insetGrouped)
        }
    }
}

struct HealthDetailsView: View {
    @AppStorage("height") private var height: String = ""
    @AppStorage("weight") private var weight: String = ""
    @AppStorage("birthDate") private var birthDate = Date()
    @AppStorage("Sex") private var sex: String = ""
    
    let sexOptions = [
            "Female",
            "Male",
            "Not Applicable"
        ]
    
    var bmi: Double? {
            if let h = Double(height), let w = Double(weight), h > 0 {
                let heightInMeters = h / 100
                let result = w / (heightInMeters * heightInMeters)
                return result
            }
            return nil
        }
    
    var body: some View {
        Form {
            DatePicker("Date of Birth", selection: $birthDate, in: ...Date(), displayedComponents: .date)
            
            Picker("Sex", selection: $sex) {
                ForEach(sexOptions, id: \.self) { sex in
                    Text(sex).tag(sex)
                }
            }
            .pickerStyle(.menu)
            
            Section(header: Text("Body Metrics")) {
                HStack {
                    Text("Height")
                    Spacer()
                    TextField("Not Set", text: $height)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                    Text("cm")
                        .foregroundColor(.gray)
                }
                
                HStack {
                    Text("Weight")
                    Spacer()
                    TextField("Not Set", text: $weight)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                    Text("kg")
                        .foregroundColor(.gray)
                }
            }

            Section(header: Text("BMI")) {
                if let bmiValue = bmi {
                    Text(String(format: "%.2f", bmiValue))
                        .font(.title3)
                        .foregroundColor(.blue)
                } else {
                    Text("—")
                        .foregroundColor(.gray)
                }
            }
        }
        .navigationTitle("Health Details")
    }
}


#Preview {
    SettingsPage()
}
