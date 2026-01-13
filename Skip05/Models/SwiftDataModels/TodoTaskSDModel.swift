//
//  TodoTaskModel.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 03.10.2025.
//
import SwiftData
import Foundation

@Model
class TodoTaskSD {
    var id: UUID
    var name: String
    var dueDate: Date
    var isDone: Bool
    @Relationship(deleteRule: .cascade, inverse: \TodoSubtaskSD.task)
    var subtasks: [TodoSubtaskSD]
    var isNotificationEnabled: Bool = false
    var isHidden: Bool = false


    init(name: String, dueDate: Date, isHidden: Bool) {
        self.id = UUID()
        self.name = name
        self.dueDate = dueDate
        self.isDone = false
        self.subtasks = []
        self.isHidden = isHidden
    }
}
