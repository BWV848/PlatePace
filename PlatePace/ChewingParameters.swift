//
//  ChewingParameters.swift
//  PlatePace
//
//  Created by leuco on 2025/7/13.
//

import Foundation
import SwiftData

class ChewingParameters: ObservableObject {
    @Published var numberOfChews: Int = 20
    @Published var chewSpeed: Int = 20
    @Published var intervalBetweenBites: Int = 5
}
