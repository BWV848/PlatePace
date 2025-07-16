//
//  Record.swift
//  PlatePace
//
//  Created by leuco on 2025/7/14.
//

import Foundation
import SwiftData

@Model
class Record {
    var date: Date
    var duration: TimeInterval

    init(date: Date = Date(), duration: TimeInterval) {
        self.date = date
        self.duration = duration
    }
}

