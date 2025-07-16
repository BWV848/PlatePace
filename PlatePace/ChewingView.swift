//
//  ChewingView.swift
//  PlatePace
//
//  Created by leuco on 2025/7/6.
//

import SwiftUI
import AudioToolbox

struct ChewingView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var settings: ChewingParameters
    
    var totalCount: Int {
        settings.numberOfChews
    }
    
    var animationDuration: Double {
        // The higher the speed level, the shorter the animation duration.
        let minDuration = 0.5
        let maxDuration = 1.0
        let clampedSpeed = max(1, min(20, settings.chewSpeed))
        return maxDuration - (Double(clampedSpeed - 1) / 9.0) * (maxDuration - minDuration)
    }
    
    @State private var isRunning = false
    @State private var scale: CGFloat = 1.0
    @State private var count = 0 //remaining chews
    @State private var animationCount = 0
    @State private var timeElapsed: TimeInterval = 0.0
    @State private var isPaused = false
    @State private var isInRest = false //interval
    
    @State private var timer: Timer?
    
    var progress: Double {
        Double(count) / Double(totalCount)
    }
    
    var body: some View {
        VStack(spacing: 40) {
            ZStack {
                Circle()
                    .trim(from: 0.0, to: progress)
                    .stroke(
                        Color.black,
                        style: StrokeStyle(lineWidth: 30, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .frame(width: 250, height: 250)
                    .scaleEffect(scale)
                
                Circle()
                    .stroke(
                        Color.black.opacity(0.8),
                        style: StrokeStyle(lineWidth: 30, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .frame(width: 250, height: 250)
                    .scaleEffect(scale)
                
                Circle()
                    .fill(Color.black.opacity(0.8))
                    .frame(width: 225, height: 225)
                    .scaleEffect(scale)
                
                Text("\(count)")
                    .font(.largeTitle)
                    .foregroundColor(.white.opacity(0.8))
            }
            
            Spacer()
                .frame(width: 5, height: 5)
            
            Text("total eating time:")
                .font(.system(size: 25, design: .monospaced))
                .foregroundColor(.black)
            
            Text(formatTime(timeElapsed))
                .font(.system(size: 35, design: .monospaced))
                .foregroundColor(.black)
            
            HStack(spacing: 40) {
                Button(action: {
                    if !isRunning {
                        startSession()
                        
                    } else {
                        isPaused.toggle()
                    }
                }) {
                    Text(!isRunning ? "Start" : (isPaused ? "Resume" : "Pause"))
                        .frame(width: 100, height: 100)
                        .background(Color.black)
                        .foregroundColor(.white)
                        .clipShape(Circle())
                }
                
                Button(action: {
                    stopSession()
                }) {
                    Text("Stop")
                        .frame(width: 100, height: 100)
                        .background(Color.gray)
                        .foregroundColor(.white)
                        .clipShape(Circle())
                }
            }
        }
        .onDisappear {
            stopSession()
        }
        .padding()
    }
    
    //It seems that stopSession() must to be placed before startSession(), if stopSession() is called in startSession().
    func stopSession() {
        guard isRunning else { return }

        timer?.invalidate()
        timer = nil
        isRunning = false
        isPaused = false

        let record = Record(duration: timeElapsed)
        modelContext.insert(record)

        animationCount = 0
        count = totalCount
        scale = 1.0
    }

    
    func pauseSession() {
        isPaused = true
    }
    
    func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        let fraction = Int((time - floor(time)) * 100)
        return String(format: "%02d:%02d.%02d", minutes, seconds, fraction)
    }
    
    func playSystemChewSound() {
        AudioServicesPlaySystemSound(1104)
    }
    
    func startSession() {
        stopSession()
        
        isRunning = true
        isPaused = false
        
        if timer != nil {
            return
        }
        
        animationCount = 0
        count = totalCount
        timeElapsed = 0.0
        
        withAnimation(Animation.easeInOut(duration: animationDuration).repeatForever(autoreverses: true)) {
            scale = 1.1
        }
        
        timer = Timer.scheduledTimer(withTimeInterval: animationDuration, repeats: true) { _ in
            if isPaused { return }

            withAnimation {
                scale = (scale == 1.0) ? 1.1 : 1.0
            }

            if isInRest {
                timeElapsed += animationDuration
                return
            }

            if scale == 1.1 {
                animationCount += 1
                count = max(totalCount - animationCount, 0)
                playSystemChewSound()
            }

            timeElapsed += animationDuration

            if animationCount >= totalCount {
                animationCount = 0
                isInRest = true
                count = totalCount
                scale = 1.0
                
                //intervalBetweenBites
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(settings.intervalBetweenBites)) {
                    isInRest = false
                }
            }
        }
    }
}

#Preview {
    ChewingView()
        .environmentObject(ChewingParameters())
}
