//
//  Item.swift
//  Voltis
//
//  Created by Ashish K P on 17/05/26.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
