//
//  ChewingMode.swift
//  PlatePace
//
//  Created by leuco on 2025/7/19.
//

import Foundation
import SwiftData

@Model
class ChewingMode {
    var name: String
    var numberOfChews: Int
    var chewSpeed: Int
    var intervalBetweenBites: Int
    
    init(name: String, numberOfChews: Int, chewSpeed: Int, intervalBetweenBites: Int) {
        self.name = name
        self.numberOfChews = numberOfChews
        self.chewSpeed = chewSpeed
        self.intervalBetweenBites = intervalBetweenBites
    }
}
