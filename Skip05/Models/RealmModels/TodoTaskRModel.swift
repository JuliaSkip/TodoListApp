//
//  TodoTaskModel.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 03.10.2025.
//
import RealmSwift
import Foundation

class TodoTaskR: Object{
    @Persisted(primaryKey: true) var _id: ObjectId
    @Persisted var name: String = ""
    @Persisted var dueDate: Date
    @Persisted var isDone: Bool
    @Persisted var subtasks = RealmSwift.List<TodoSubtaskR>()
    @Persisted var isNotificationEnabled: Bool = false
    @Persisted var isHidden: Bool

    
    convenience init(name: String, dueDate: Date, isHidden: Bool = false) {
        self.init()
        self.name = name
        self.dueDate = dueDate
        self.isDone = false
        self.isHidden = isHidden
    }
}
