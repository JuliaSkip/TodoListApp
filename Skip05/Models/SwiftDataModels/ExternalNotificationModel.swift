//
//  ExternalNotififcation.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 10.10.2025.
//

import Foundation
import SwiftData

@Model
class ExternalNotification {
    enum Status: String, Codable {
        case received
        case accepted
        case declined
    }
    
    var statusSortOrder: Int {
        switch status {
        case .received: return 0
        case .accepted: return 1
        case .declined: return 2
        }
    }
    
    var id: String
    var title: String
    var body: String
    var dueDate: Date
    var status: Status
    
    init(id: String = UUID().uuidString, title: String, body: String, dueDate: Date, status: Status) {
        self.id = id
        self.title = title
        self.body = body
        self.dueDate = dueDate
        self.status = status
    }
}

