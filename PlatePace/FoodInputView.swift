//
//  FoodInputView.swift
//  PlatePace
//
//  Created by leuco on 2025/7/26.
//

import SwiftUI
import Foundation

struct ChewingSuggestion: Decodable {
    var numberOfChews: Int
    var chewSpeed: Int
    var intervalBetweenBites: Int
}

struct FoodInputView: View {
    @State private var foodType: String = ""
    @State private var mealSize: String = "Medium"
    @State private var foodTexture: String = "Normal"
    
    let mealSizes = ["Small", "Medium", "Large"]
    let textures = ["Soft", "Normal", "Hard"]
    
    var onSubmit: ((String, String, String) -> Void)?
    
    @State private var aiResponse: String? = nil
    @State private var showResponse = false
    @State private var showError = false
    
    @EnvironmentObject var settings: ChewingParameters
    @Binding var selectedTab: Int
    @Binding var showingFoodInput: Bool
    
    let requestType: AIRequestType


    var body: some View {
        Form {
            Section(header: Text("Food Details")) {
                TextField("Food Type", text: $foodType)
                
                Picker("Meal Size", selection: $mealSize) {
                    ForEach(mealSizes, id: \.self) { size in
                        Text(size)
                    }
                }
                
                Picker("Texture", selection: $foodTexture) {
                    ForEach(textures, id: \.self) { texture in
                        Text(texture)
                    }
                }
            }
            
            Button("Submit") {
                let payload = buildUserFoodPayload(
                    foodType: foodType,
                    mealSize: mealSize,
                    foodTexture: foodTexture
                )
                
                if let jsonData = try? JSONSerialization.data(withJSONObject: payload, options: .prettyPrinted),
                   let jsonString = String(data: jsonData, encoding: .utf8) {
                    
                    print("JSON to send:\n\(jsonString)")
                    
                    let prompt: String

                    switch requestType {
                    case .rhythmRecommendation:
                        prompt =  """
                        Based on the following user and food information in JSON format:

                        - Use user physical data (height, weight, sex, birthDate) and food properties (type, size, texture)
                        - Recommend chewing parameters:
                          - numberOfChews: number of chews per bite.
                          - chewSpeed: the higher the speed level, the faster the user eats. Normal speed is 10.
                          - intervalBetweenBites: pause duration between bites (in seconds).Normal interval is 5.

                        JSON input:
                        \(jsonString)
                        
                        Please respond in pure JSON format only, **without any markdown formatting or code blocks**, no explanations.
                        The format should be:
                        {
                          "numberOfChews": Int,
                          "chewSpeed": Int,
                          "intervalBetweenBites": Int
                        }

                        """

                    case .timeEstimator:
                        prompt = """
                        Based on the user's physical data and food characteristics, estimate a healthy and reasonable total eating time range in minutes. Assume a mindful, slow eating pace that supports digestion.

                        JSON input:
                        \(jsonString)

                        Please respond with only the estimated total eating time range in natural language, such as "It should take about 15 to 20 minutes to finish this meal."
                        """
                    }
                    
                    sendToGemini(prompt: prompt) { result in
                        DispatchQueue.main.async {
                            switch result {
                            case .success(let reply):
                                print("AI raw reply: \(reply)")
                                
                                if requestType == .timeEstimator {
                                                    aiResponse = reply
                                                    showError = true
                                                    return
                                                }
                                
                                if let suggestion = parseRecommendation(reply) {
                                    print("Parsed Suggestion: \(suggestion)")

                                    settings.numberOfChews = suggestion.numberOfChews
                                    settings.chewSpeed = suggestion.chewSpeed
                                    settings.intervalBetweenBites = suggestion.intervalBetweenBites

                                    selectedTab = 0
                                    aiResponse = "\(suggestion)"
                                    showError = true
                                    
                                } else {
                                    aiResponse = "Could not parse AI response."
                                    showError = true
                                }
                            case .failure(let error):
//                                aiResponse = "Failed to get response: \(error.localizedDescription)"
                                aiResponse = "Oops! We couldn’t connect to the AI. Please check your internet and try again. \(error.localizedDescription)"
                                showError = true
                            }
                        }
                    }
                }
            }
            .disabled(foodType.isEmpty)
            .buttonStyle(.borderedProminent)
        }
        .navigationTitle("Food Info")
//        .alert("AI Recommendation", isPresented: $showResponse, actions: {
//            Button("OK", role: .cancel) { }
//        }, message: {
//            Text(aiResponse ?? "No reply")
//        })
//        .alert("Error", isPresented: $showError, actions: {
//            Button("OK", role: .cancel) { }
//        }, message: {
//            Text(aiResponse ?? "Something went wrong.")
//        })
        .alert("AI Response", isPresented: $showError, actions: {
            Button("OK", role: .cancel) {
                showingFoodInput = false
            }
        }, message: {
            Text(aiResponse ?? "Your parameters have been set.")
        })
    }
    
    
    func buildUserFoodPayload(foodType: String, mealSize: String, foodTexture: String) -> [String: Any] {
        let height = UserDefaults.standard.string(forKey: "height") ?? "unknown"
        let weight = UserDefaults.standard.string(forKey: "weight") ?? "unknown"
        let sex = UserDefaults.standard.string(forKey: "Sex") ?? "unknown"
        let birthDate = UserDefaults.standard.object(forKey: "birthDate") as? Date ?? Date()
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"

        return [
            "user": [
                "height": height,
                "weight": weight,
                "sex": sex,
                "birthDate": formatter.string(from: birthDate)
            ],
            "food": [
                "foodType": foodType,
                "mealSize": mealSize,
                "foodTexture": foodTexture
            ]
        ]
    }

    func sendToGemini(prompt: String, completion: @escaping (Result<String, Error>) -> Void) {
        let apiKey = ProcessInfo.processInfo.environment["GEMINI_API_KEY"] ?? ""
        let url = URL(string: "https://generativelanguage.googleapis.com/v1/models/gemini-1.5-flash:generateContent?key=\(apiKey)")!
        let requestBody: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        ["text": prompt]
                    ]
                ]
            ]
        ]
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody, options: [])
        } catch {
            completion(.failure(error))
            return
        }

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(NSError(domain: "No data", code: 0)))
                return
            }

            print("Raw response: \(String(data: data, encoding: .utf8) ?? "N/A")")

            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let candidates = json["candidates"] as? [[String: Any]],
                   let first = candidates.first,
                   let content = first["content"] as? [String: Any],
                   let parts = content["parts"] as? [[String: Any]],
                   let text = parts.first?["text"] as? String {
                    completion(.success(text))
                } else {
                    completion(.failure(NSError(domain: "Invalid response", code: 1)))
                }
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
    
    func parseRecommendation(_ text: String) -> ChewingSuggestion? {
        let cleanedText = text
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let data = cleanedText.data(using: .utf8) else { return nil }

        do {
            let suggestion = try JSONDecoder().decode(ChewingSuggestion.self, from: data)
            return suggestion
        } catch {
            print("JSON decode error: \(error)")
            print("AI response: \(text)")
            return nil
        }
    }

}

#Preview {
    FoodInputView(
        onSubmit: { _, _, _ in },
        selectedTab: .constant(0),
        showingFoodInput: .constant(true),
        requestType: .rhythmRecommendation
    )
    .environmentObject(ChewingParameters())
}


