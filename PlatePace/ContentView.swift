//
//  ContentView.swift
//  PlatePace
//
//  Created by leuco on 2025/6/26.

import SwiftUI
import SwiftData
import Foundation

enum AIRequestType {
    case rhythmRecommendation
    case timeEstimator
}

struct ContentView: View {
    @EnvironmentObject var settings: ChewingParameters
    @Environment(\.modelContext) private var context
    
    @State private var showingSaveSheet = false
    @State private var newModeName = ""
    @State private var selectedModeName: String? = nil
    @State private var selectedTab = 0
    
    @State private var showingFoodInput = false
    @State private var foodInputResult: String? = nil
    @State private var currentRequestType: AIRequestType = .rhythmRecommendation
    
    var body: some View {
        TabView(selection: $selectedTab) {
            
            NavigationView {
                VStack {
    
                    Button("AI Rhythm Recommendation") {
                        showingFoodInput = true
                        currentRequestType = .rhythmRecommendation
                    }
//                    .padding()
                    .buttonStyle(.bordered)

                    Button("AI Eating Time Estimator") {
                        showingFoodInput = true
                        currentRequestType = .timeEstimator
                    }
                    .padding()
                    .buttonStyle(.bordered)
                    .sheet(isPresented: $showingFoodInput) {
                        FoodInputView(
                            onSubmit: { foodType, mealSize, foodTexture in
                                print("Got food data: \(foodType), \(mealSize), \(foodTexture)")
                                showingFoodInput = false
                            },
                            selectedTab: $selectedTab,
                            showingFoodInput: $showingFoodInput,
                            requestType: currentRequestType
                        )
                        .environmentObject(settings)
                    }
        
                    if let name = selectedModeName {
                        Text("Current Mode: \(name)")
                            .font(.headline)
                    }
                    
                    HStack {
                        PickView(name: "number of chews", value: $settings.numberOfChews)
                        PickView(name: "chew speed",value: $settings.chewSpeed)
                        //maybe need to explain what does this parameter mean to the user
                    }
                    
                    HStack {
                        PickView(name: "interval between bites", value: $settings.intervalBetweenBites)
                    }
                    
                    
                    
                    Button("Save as Mode") {
                        showingSaveSheet = true
                    }
//                    .padding()
                    .buttonStyle(.borderedProminent)
                    
                    NavigationLink(destination: ChewingView().environmentObject(settings)) {
                        Text("Start Chewing")
                    }
                    .padding()
                    .buttonStyle(.borderedProminent)
                }
//                .navigationTitle("Chewing Setup")
                .sheet(isPresented: $showingSaveSheet) {
                    VStack(spacing: 16) {
                        Text("Save as Mode")
                            .font(.headline)

                        TextField("Enter mode name", text: $newModeName)
                            .textFieldStyle(.roundedBorder)
                            .padding(.horizontal)

                        Button("Save") {
                            let newMode = ChewingMode(
                                name: newModeName,
                                numberOfChews: settings.numberOfChews,
                                chewSpeed: settings.chewSpeed,
                                intervalBetweenBites: settings.intervalBetweenBites
                            )
                            context.insert(newMode)
                            newModeName = ""
                            showingSaveSheet = false
                        }
                        .disabled(newModeName.isEmpty)
                        .buttonStyle(.borderedProminent)
                        Button("Cancel", role: .cancel) {
                            showingSaveSheet = false
                            newModeName = ""
                        }
                    }
                    .padding()
                }
                .padding()
            }
            //This tab needs to be in a view file.
            .tabItem {
                Image(systemName: "house.fill")
            }
            .tag(0)
            
            ModePage(
                selectedModeName: $selectedModeName,
                selectedTab: $selectedTab
            )
            .environmentObject(settings)
            .tabItem {
                Image(systemName: "circle.fill")
            }
            .tag(1)
            
            
            HistoryPage()
                .tabItem {
                    Image(systemName: "clock.fill")
                }
            
            SettingsPage()
                .tabItem {
                    Image(systemName: "gearshape.fill")
                }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(ChewingParameters())
}

