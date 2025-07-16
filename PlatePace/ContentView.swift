//
//  ContentView.swift
//  PlatePace
//
//  Created by leuco on 2025/6/26.


import SwiftUI

struct ContentView: View {
    @EnvironmentObject var settings: ChewingParameters
    
    var body: some View {
        TabView {
            NavigationView {
                VStack {
                    HStack {
                        PickView(name: "number of chews", value: $settings.numberOfChews)
                        PickView(name: "chew speed",value: $settings.chewSpeed)
                        //maybe need to explain what does this parameter mean to the user
                    }
                    
                    HStack {
                        PickView(name: "interval between bites", value: $settings.intervalBetweenBites)
                    }
                    
                    NavigationLink(destination: ChewingView().environmentObject(settings)) {
                        Text("Start Chewing")
                            .frame(width: 150, height: 60)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                    
                }
            }
            .tabItem {
                Image(systemName: "house.fill")
            }
            
            ModePage()
                .tabItem {
                    Image(systemName: "circle.fill")
                }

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

