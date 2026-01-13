//
//  TodoSubtaskViewModel.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 03.10.2025.
//

import SwiftData
import Foundation

@Model
class TodoSubtaskSD {
    var id: UUID
    var name: String
    var isDone: Bool
    var task: TodoTaskSD
    var isNotificationEnabled: Bool = false

    init(name: String, task: TodoTaskSD) {
        self.id = UUID()
        self.name = name
        self.isDone = false
        self.task = task
    }
}
